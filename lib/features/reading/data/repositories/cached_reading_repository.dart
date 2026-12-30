import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/question.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/features/reading/data/datasources/reading_cache_local_data_source.dart';
import 'package:fpdart/fpdart.dart';

/// The cache in front of a [ReadingRepository]: memory first, then the
/// persisted copy, then the network — so a cold start offline still opens
/// on a reading (flagged stale, below) instead of an error screen.
///
/// ## ONE ENTRY COVERS THE VERSES **AND** THE QUESTIONS
///
/// `GET /readings/today/{en,ar}` is one payload holding both (`verses` and
/// `questions`, AGENT_CONTEXT §5), so `/reading`, `/quiz` and `/` are three
/// views of one resource. Caching per screen would fetch the same JSON three
/// times per visit; caching the port caches it once, and every consumer —
/// including a consumer added later — inherits the behaviour without knowing
/// this class exists.
///
/// ## WHAT COUNTS AS A HIT
///
/// An entry is a hit when it was **fetched on the device's current calendar
/// day**. Nothing else is checked, because there is nothing else that can be
/// checked honestly:
///
/// * `ScriptureText.scheduledDate` is **not** used as the key. The deployed
///   backend's only seeded row still says `scheduled_date: 2026-10-19` while
///   answering 200, so a rule of "the payload must say today" would reject the
///   one reading the server ever serves and the cache would never hit against
///   the default target.
/// * The reading is daily, so a day boundary is the only boundary that means
///   anything. A servant scheduling a reading mid-day, or an answer landing on
///   another device, is what **pull-to-refresh** (`forceRefresh: true`) is for.
/// * An entry fetched on an **earlier** day is not a hit, but it is a
///   fallback: the network is asked first, and only when that fails does the
///   reader get the stored copy — flagged `ScriptureText.isStale` so the
///   screen can say so. Serving yesterday silently would be the wrong-day
///   bug; refusing it offline would strand a reader who already had the
///   words. A **forced** read never falls back: pull-to-refresh failing
///   keeps what is on screen, it does not reach into the store.
///
/// ## WHAT INVALIDATES
///
/// `submitAnswer` writes to the same resource: `already_answered`,
/// `user_answer`, `is_correct`, `total_points_earned_today` and `current_streak`
/// all change. A success — and a **409**, which says the server has already
/// recorded an answer this client has not seen — drops both arms. Any other
/// failure changes nothing on the server, so it changes nothing here.
/// Both copies are dropped together — memory and disk — because a submit's
/// `already_answered` is wrong in both.
///
/// Every started request takes a per-language [generation][_generations]. A
/// response is stored only if its generation is still the current one, so a
/// request that was in flight across a submit (or across a newer forced
/// refresh) cannot put pre-submit data back into the cache.
///
/// ## WHAT A FAILURE DOES
///
/// A miss with nothing stored behind it returns the failure and stores
/// nothing: the next read tries the network again. An expired stored copy
/// turns that failure into a stale answer (above). A **refresh** that fails
/// leaves the previous entry intact — the reader keeps the passage already
/// on screen, and this class does not decide what the screen says about it.
///
/// ## WHEN THERE IS NO DISK
///
/// The local cache is optional (`localCache`), which is what the unit fakes
/// use: memory-only, exactly the behaviour this class had before persistence.
/// Production always passes one (see `home_module.dart`). A disk that throws
/// on read or write is treated as absent — a cache must never be the reason
/// a reading fails to load, nor the reason a good one is lost.
///
/// ## IMMUTABILITY
///
/// Freezed entities are immutable but their `List`s are not, so a stored
/// passage is frozen with [List.unmodifiable] and every caller receives the
/// frozen copy. Without that, one consumer appending to `verses` would edit the
/// passage every other consumer then reads.
final class CachedReadingRepository implements ReadingRepository {
  /// The decorated port. Positional, and private, because a private
  /// **named** parameter cannot be named by callers outside this library —
  /// the alternative is a public field the cache does not need to expose.
  /// (`_localCache` below is the exception that proves it: a private named
  /// initializing formal, called `localCache:` from outside.)
  CachedReadingRepository(
    this._inner, {
    DateTime Function()? clock,
    this._localCache,
  }) : _clock = clock ?? DateTime.now;

  final ReadingRepository _inner;

  /// The persisted copy, or `null` for memory-only (tests). See the class doc.
  final ReadingCacheLocalDataSource? _localCache;

  /// Injectable so "expires at midnight" is testable without waiting for
  /// midnight. Production passes [DateTime.now].
  final DateTime Function() _clock;

  final Map<ReadingLanguage, _CachedPassage> _passages =
      <ReadingLanguage, _CachedPassage>{};

  /// The request currently in flight per language, so a screen that opens twice
  /// in the same frame makes one call rather than two. A **forced** read never
  /// joins one: "pull to refresh" means ask the server again.
  final Map<ReadingLanguage, _PendingRead> _pending =
      <ReadingLanguage, _PendingRead>{};

  /// Bumped by every started request and by every invalidation. A response is
  /// stored only when its own generation is still current.
  final Map<ReadingLanguage, int> _generations = <ReadingLanguage, int>{};

  @override
  Future<Result<ScriptureText>> todayScripture({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) async {
    final DateTime now = _clock();

    if (!forceRefresh) {
      final _CachedPassage? cached = _passages[language];
      if (cached != null && _isSameLocalDay(cached.fetchedAt, now)) {
        return Result<ScriptureText>.of(cached.passage);
      }

      final _PendingRead? pending = _pending[language];
      if (pending != null) return pending.result;
    }

    final int generation = (_generations[language] ?? 0) + 1;
    _generations[language] = generation;

    // The request runs as a closure so registering it below is still
    // synchronous: a second call in the same frame must find the pending
    // entry before either caller suspends. The disk read therefore lives
    // *inside* the request, and is skipped entirely when there is no disk —
    // which keeps the memory-only path synchronous all the way to the
    // inner call, as the deduplication tests assert.
    final Future<Result<ScriptureText>> request = () async {
      // The expired stored copy, held only until the network answers: the
      // stale fallback, never a hit (see the class doc).
      _CachedPassage? stale;

      if (!forceRefresh && _localCache != null) {
        final StoredPassage? stored = await _readStored(language);
        if (stored != null) {
          if (_isSameLocalDay(stored.fetchedAt, now)) {
            final ScriptureText frozen = _freeze(stored.passage);
            _forgetPending(language, generation);
            if (_generations[language] == generation) {
              _passages[language] = _CachedPassage(
                passage: frozen,
                fetchedAt: stored.fetchedAt,
              );
            }
            return Result<ScriptureText>.of(frozen);
          }
          stale = _CachedPassage(
            passage: stored.passage,
            fetchedAt: stored.fetchedAt,
          );
        }
      }

      final Result<ScriptureText> result = await _inner.todayScripture(
        language: language,
        forceRefresh: forceRefresh,
      );

      if (_generations[language] != generation) {
        // Superseded while in flight: this caller still gets its answer,
        // but it stores nothing — memory or disk — and falls back to
        // nothing. The newer request owns both.
        return result.map(_freeze);
      }
      _forgetPending(language, generation);

      if (result case Right<Failure, ScriptureText>(:final value)) {
        final ScriptureText frozen = _freeze(value);
        _passages[language] = _CachedPassage(passage: frozen, fetchedAt: now);
        await _writeStored(language, frozen, now);
        return Result<ScriptureText>.of(frozen);
      }

      final _CachedPassage? expired = stale;
      if (expired != null) {
        return Result<ScriptureText>.of(
          _freeze(expired.passage).copyWith(isStale: true),
        );
      }
      return result;
    }();

    _pending[language] = _PendingRead(generation: generation, result: request);
    return request;
  }

  @override
  Future<Result<TodayReading>> today({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) async => (await todayScripture(
    language: language,
    forceRefresh: forceRefresh,
  )).map((ScriptureText passage) => passage.toTodayReading());

  @override
  Future<Result<SubmitResult>> submitAnswer({
    required String readingId,
    required String questionId,
    required String answer,
  }) async {
    final Result<SubmitResult> result = await _inner.submitAnswer(
      readingId: readingId,
      questionId: questionId,
      answer: answer,
    );

    switch (result) {
      case Right<Failure, SubmitResult>():
        await _invalidate();
      case Left<Failure, SubmitResult>(:final Failure value)
          when value.kind == FailureKind.conflict || value.statusCode == 409:
        await _invalidate();
      case Left<Failure, SubmitResult>():
        break;
    }

    return result;
  }

  Future<void> _invalidate() async {
    _passages.clear();
    _pending.clear();
    for (final ReadingLanguage language in ReadingLanguage.values) {
      _generations[language] = (_generations[language] ?? 0) + 1;
    }
    await _clearStored();
  }

  void _forgetPending(ReadingLanguage language, int generation) {
    final _PendingRead? current = _pending[language];
    if (current != null && current.generation == generation) {
      _pending.remove(language);
    }
  }

  /// The stored copy, or `null` when there is none — or when the disk cannot
  /// answer. A cache read must never fail a reading (see the class doc).
  Future<StoredPassage?> _readStored(ReadingLanguage language) async {
    final ReadingCacheLocalDataSource? local = _localCache;
    if (local == null) return null;
    try {
      return await local.read(language);
    } on Object {
      return null;
    }
  }

  Future<void> _writeStored(
    ReadingLanguage language,
    ScriptureText passage,
    DateTime fetchedAt,
  ) async {
    final ReadingCacheLocalDataSource? local = _localCache;
    if (local == null) return;
    try {
      await local.write(language, passage, fetchedAt);
    } on Object {
      // A failed write loses persistence only; the read already succeeded.
      return;
    }
  }

  Future<void> _clearStored() async {
    final ReadingCacheLocalDataSource? local = _localCache;
    if (local == null) return;
    try {
      await local.clear();
    } on Object {
      // Memory is already cleared; a disk that cannot be cleared must not
      // turn a completed submit into a failure.
      return;
    }
  }

  static ScriptureText _freeze(ScriptureText passage) => passage.copyWith(
    verses: List<Verse>.unmodifiable(passage.verses),
    questions: List<Question>.unmodifiable(passage.questions),
  );

  static bool _isSameLocalDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

final class _CachedPassage {
  const _CachedPassage({required this.passage, required this.fetchedAt});

  final ScriptureText passage;

  final DateTime fetchedAt;
}

final class _PendingRead {
  const _PendingRead({required this.generation, required this.result});

  final int generation;

  final Future<Result<ScriptureText>> result;
}
