import 'dart:async';

import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/question.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/features/reading/data/datasources/reading_cache_local_data_source.dart';
import 'package:evangelion/features/reading/data/repositories/cached_reading_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../../support/contract_payloads.dart';
import '../../../support/home_harness.dart';

/// `CachedReadingRepository` — the session cache behind `/reading`, `/quiz` and
/// `/`.
///
/// ## WHAT THIS FILE IS PROTECTING
///
/// The cache is an optimisation, so every test here is a way it could become a
/// **correctness** bug instead:
///
/// * a hit that is really yesterday's reading (the reader sees the wrong day),
/// * an AR read answered by the EN entry (the reader sees the wrong language),
/// * a refresh that does not refresh (the gesture is a lie),
/// * a failure that poisons the entry (a working network stops working),
/// * a stale in-flight response that lands after a submit and restores the
///   pre-submit `already_answered` flags,
/// * a shared mutable list that lets one caller edit another's passage.
///
/// ## WHY THE CLOCK IS A PARAMETER
///
/// "Expires at midnight" is only testable if the test owns the clock. The
/// production default is `DateTime.now`; every expiry row here advances a
/// mutable [DateTime] and asserts the boundary at 23:59:59 → 00:00:00.
///
/// ## WHY THE INNER PORT IS A HAND-WRITTEN FAKE AND NOT A MOCK
///
/// `dio_repositories_test.dart`'s reason, and it bites harder here: the cache's
/// whole job is *how many times* it calls the inner port, and a mock that
/// answers `null` for an unstubbed call would make "the second read did not
/// cross the network" pass for the wrong reason.
void main() {
  late _ControlledReadingRepository inner;
  late DateTime now;
  late CachedReadingRepository cache;

  setUp(() {
    inner = _ControlledReadingRepository();
    now = DateTime(2026, 12, 15, 9);
    cache = CachedReadingRepository(inner, clock: () => now);
  });

  group('a miss then a hit', () {
    test(
      'the first read crosses the network and the second does not',
      () async {
        final Result<ScriptureText> first = await cache.todayScripture(
          language: ReadingLanguage.english,
        );
        final Result<ScriptureText> second = await cache.todayScripture(
          language: ReadingLanguage.english,
        );

        expect(inner.calls, 1, reason: 'the second read must be a cache hit');
        expect(second, first, reason: 'a hit answers the stored passage');
        expect(_scriptureOf(second), liveEnglishScripture);
      },
    );

    test(
      'EN and AR are separate entries, because they are separate payloads',
      () async {
        await cache.todayScripture(language: ReadingLanguage.english);
        await cache.todayScripture(language: ReadingLanguage.arabic);
        await cache.todayScripture(language: ReadingLanguage.english);
        await cache.todayScripture(language: ReadingLanguage.arabic);

        expect(inner.calls, 2);
        expect(inner.asked, <ReadingLanguage>[
          ReadingLanguage.english,
          ReadingLanguage.arabic,
        ]);
      },
    );

    test(
      'a hit answers the arm it was asked for, not the first one stored',
      () async {
        await cache.todayScripture(language: ReadingLanguage.english);
        final Result<ScriptureText> arabic = await cache.todayScripture(
          language: ReadingLanguage.arabic,
        );

        expect(_scriptureOf(arabic).language, ReadingLanguage.arabic);
      },
    );

    test(
      '`today` is answered from the same entry as `todayScripture`',
      () async {
        await cache.todayScripture(language: ReadingLanguage.english);
        final Result<TodayReading> narrow = await cache.today(
          language: ReadingLanguage.english,
        );

        expect(inner.calls, 1, reason: 'one payload, two projections');
        expect(_readingOf(narrow).reference, liveEnglishScripture.reference);
      },
    );

    test('`today` can be forced too', () async {
      await cache.today(language: ReadingLanguage.english);
      await cache.today(language: ReadingLanguage.english, forceRefresh: true);

      expect(inner.calls, 2);
      expect(inner.forced, <bool>[false, true]);
    });
  });

  group('forceRefresh', () {
    test('bypasses a fresh entry and replaces it', () async {
      await cache.todayScripture(language: ReadingLanguage.english);

      inner.next = Result<ScriptureText>.of(
        liveEnglishScripture.copyWith(reference: 'John 3:16'),
      );
      final Result<ScriptureText> refreshed = await cache.todayScripture(
        language: ReadingLanguage.english,
        forceRefresh: true,
      );

      expect(inner.calls, 2);
      expect(inner.forced, <bool>[false, true]);
      expect(_scriptureOf(refreshed).reference, 'John 3:16');

      final Result<ScriptureText> after = await cache.todayScripture(
        language: ReadingLanguage.english,
      );
      expect(inner.calls, 2, reason: 'the replacement is what is now cached');
      expect(_scriptureOf(after).reference, 'John 3:16');
    });

    test(
      'a forced read that fails leaves the previous entry in place',
      () async {
        await cache.todayScripture(language: ReadingLanguage.english);
        inner.next = const Left<Failure, ScriptureText>(offlineFailure);

        final Result<ScriptureText> failed = await cache.todayScripture(
          language: ReadingLanguage.english,
          forceRefresh: true,
        );
        expect(failed.isLeft(), isTrue);

        final Result<ScriptureText> after = await cache.todayScripture(
          language: ReadingLanguage.english,
        );
        expect(inner.calls, 2);
        expect(_scriptureOf(after), liveEnglishScripture);
      },
    );
  });

  group('midnight expiry', () {
    test('an entry fetched earlier the same day is still fresh', () async {
      now = DateTime(2026, 12, 15, 0, 0, 1);
      await cache.todayScripture(language: ReadingLanguage.english);

      now = DateTime(2026, 12, 15, 23, 59, 59);
      await cache.todayScripture(language: ReadingLanguage.english);

      expect(inner.calls, 1);
    });

    test('an entry fetched yesterday is not served at 00:00:00', () async {
      now = DateTime(2026, 12, 15, 23, 59, 59);
      await cache.todayScripture(language: ReadingLanguage.english);

      now = DateTime(2026, 12, 16);
      await cache.todayScripture(language: ReadingLanguage.english);

      expect(inner.calls, 2, reason: 'the day rolled over');
    });

    test('a stale entry is NOT served when the network fails', () async {
      now = DateTime(2026, 12, 15, 23, 59, 59);
      await cache.todayScripture(language: ReadingLanguage.english);

      now = DateTime(2026, 12, 16, 8);
      inner.next = const Left<Failure, ScriptureText>(offlineFailure);

      final Result<ScriptureText> result = await cache.todayScripture(
        language: ReadingLanguage.english,
      );

      expect(
        result.isLeft(),
        isTrue,
        reason:
            "yesterday's passage shown as today's is worse than an error the "
            'reader can retry',
      );
    });

    test('a failure is not cached: the next read tries again', () async {
      inner.next = const Left<Failure, ScriptureText>(offlineFailure);
      final Result<ScriptureText> failed = await cache.todayScripture(
        language: ReadingLanguage.english,
      );
      expect(failed.isLeft(), isTrue);

      inner.next = Result<ScriptureText>.of(liveEnglishScripture);
      final Result<ScriptureText> recovered = await cache.todayScripture(
        language: ReadingLanguage.english,
      );

      expect(inner.calls, 2);
      expect(_scriptureOf(recovered), liveEnglishScripture);
    });
  });

  group('in-flight deduplication', () {
    test('two concurrent reads of one language share one request', () async {
      final Completer<Result<ScriptureText>> gate =
          Completer<Result<ScriptureText>>();
      inner.gate = gate;

      final Future<Result<ScriptureText>> a = cache.todayScripture(
        language: ReadingLanguage.english,
      );
      final Future<Result<ScriptureText>> b = cache.todayScripture(
        language: ReadingLanguage.english,
      );

      expect(inner.calls, 1, reason: 'the second call joins the first');

      gate.complete(Result<ScriptureText>.of(liveEnglishScripture));

      expect(await a, await b);
      expect(inner.calls, 1);
    });

    test('a forced read does NOT join an in-flight plain read', () async {
      final Completer<Result<ScriptureText>> gate =
          Completer<Result<ScriptureText>>();
      inner.gate = gate;

      unawaited(cache.todayScripture(language: ReadingLanguage.english));
      final Future<Result<ScriptureText>> forced = cache.todayScripture(
        language: ReadingLanguage.english,
        forceRefresh: true,
      );

      expect(inner.calls, 2, reason: 'a refresh means ask again');

      gate.complete(Result<ScriptureText>.of(liveEnglishScripture));
      await forced;
    });
  });

  group('submit invalidates the entry', () {
    test('a successful submit drops BOTH arms', () async {
      await cache.todayScripture(language: ReadingLanguage.english);
      await cache.todayScripture(language: ReadingLanguage.arabic);
      expect(inner.calls, 2);

      inner.submission = const Right<Failure, SubmitResult>(
        contractSubmitAnswerFixture,
      );
      await cache.submitAnswer(
        readingId: liveEnglishScripture.readingId,
        questionId: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        answer: 'A',
      );

      await cache.todayScripture(language: ReadingLanguage.english);
      await cache.todayScripture(language: ReadingLanguage.arabic);

      expect(
        inner.calls,
        4,
        reason:
            'the payload carries already_answered, user_answer and points, all '
            'of which the submit just changed — in BOTH languages',
      );
    });

    test('a 409 drops both arms too', () async {
      await cache.todayScripture(language: ReadingLanguage.english);
      inner.submission = const Left<Failure, SubmitResult>(
        Failure(
          kind: FailureKind.conflict,
          statusCode: 409,
          message: 'This question has already been submitted by this user.',
        ),
      );

      await cache.submitAnswer(
        readingId: liveEnglishScripture.readingId,
        questionId: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        answer: 'A',
      );
      await cache.todayScripture(language: ReadingLanguage.english);

      expect(
        inner.calls,
        2,
        reason: 'a 409 says the server has an answer this client has not seen',
      );
    });

    test('a network failure on submit does not drop the entry', () async {
      await cache.todayScripture(language: ReadingLanguage.english);
      inner.submission = const Left<Failure, SubmitResult>(offlineFailure);

      await cache.submitAnswer(
        readingId: liveEnglishScripture.readingId,
        questionId: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
        answer: 'A',
      );
      await cache.todayScripture(language: ReadingLanguage.english);

      expect(
        inner.calls,
        1,
        reason: 'a submit that never reached the server changed nothing',
      );
    });

    test(
      'a response in flight across a submit cannot repopulate the entry',
      () async {
        final Completer<Result<ScriptureText>> gate =
            Completer<Result<ScriptureText>>();
        inner.gate = gate;
        final Future<Result<ScriptureText>> beforeSubmit = cache.todayScripture(
          language: ReadingLanguage.english,
        );

        inner.submission = const Right<Failure, SubmitResult>(
          contractSubmitAnswerFixture,
        );
        await cache.submitAnswer(
          readingId: liveEnglishScripture.readingId,
          questionId: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
          answer: 'A',
        );

        gate.complete(Result<ScriptureText>.of(liveEnglishScripture));
        await beforeSubmit;

        await cache.todayScripture(language: ReadingLanguage.english);
        expect(
          inner.calls,
          2,
          reason: 'the pre-submit response is stale and must not be stored',
        );
      },
    );

    test(
      'a forced response is not overwritten by an older in-flight plain one',
      () async {
        final Completer<Result<ScriptureText>> gate =
            Completer<Result<ScriptureText>>();
        inner.gate = gate;
        final Future<Result<ScriptureText>> plain = cache.todayScripture(
          language: ReadingLanguage.english,
        );

        inner.next = Result<ScriptureText>.of(
          liveEnglishScripture.copyWith(reference: 'refreshed'),
        );
        await cache.todayScripture(
          language: ReadingLanguage.english,
          forceRefresh: true,
        );

        gate.complete(
          Result<ScriptureText>.of(
            liveEnglishScripture.copyWith(reference: 'old'),
          ),
        );
        await plain;

        final Result<ScriptureText> after = await cache.todayScripture(
          language: ReadingLanguage.english,
        );
        expect(_scriptureOf(after).reference, 'refreshed');
      },
    );
  });

  group('the stored passage is immutable', () {
    test('a caller cannot mutate the cached verse list', () async {
      // A **variable**, not a literal: a list literal here would satisfy
      // `prefer_const_constructors` by making the whole payload `const`, and a
      // const list is already unmodifiable — the test would pass with no
      // defensive copy in the cache at all.
      final List<Verse> mutableVerses = <Verse>[
        const Verse(bookNumber: 43, chapter: 3, number: 1, text: 'One'),
      ];
      inner.next = Result<ScriptureText>.of(
        ScriptureText(
          readingId: 'r',
          groupId: 3,
          scheduledDate: '2026-12-15',
          language: ReadingLanguage.english,
          reference: 'John 3:1',
          translation: 'NKJV',
          verses: mutableVerses,
          questions: <Question>[],
          isFullyCompleted: false,
          pointsEarnedToday: 0,
          currentStreak: 0,
        ),
      );

      final Result<ScriptureText> first = await cache.todayScripture(
        language: ReadingLanguage.english,
      );

      expect(
        () => _scriptureOf(first).verses.add(
          const Verse(bookNumber: 43, chapter: 3, number: 2, text: 'Two'),
        ),
        throwsUnsupportedError,
        reason: 'the cache must not hand out a list its caller can edit',
      );
    });
  });

  group('the persisted copy', () {
    late _FakeReadingCacheLocalDataSource store;

    setUp(() {
      store = _FakeReadingCacheLocalDataSource();
    });

    CachedReadingRepository persisted() =>
        CachedReadingRepository(inner, clock: () => now, localCache: store);

    test(
      'a cold start the same day is served from disk without the network',
      () async {
        await persisted().todayScripture(language: ReadingLanguage.english);
        expect(store.entries, isNotEmpty, reason: 'the setup wrote a copy');
        final int callsBefore = inner.calls;

        inner.next = const Left<Failure, ScriptureText>(offlineFailure);
        final Result<ScriptureText> result = await persisted().todayScripture(
          language: ReadingLanguage.english,
        );

        expect(
          inner.calls,
          callsBefore,
          reason: 'a same-day stored copy is a hit, not a revalidation',
        );
        expect(_scriptureOf(result).verses, liveEnglishScripture.verses);
        expect(_scriptureOf(result).isStale, isFalse);
      },
    );

    test(
      'past midnight online fetches fresh and rewrites the stored copy',
      () async {
        inner.next = Result<ScriptureText>.of(
          liveEnglishScripture.copyWith(reference: 'John 3:16'),
        );
        await persisted().todayScripture(language: ReadingLanguage.english);

        now = DateTime(2026, 12, 16, 9);
        inner.next = Result<ScriptureText>.of(
          liveEnglishScripture.copyWith(reference: 'John 3:17'),
        );
        final Result<ScriptureText> fresh = await persisted().todayScripture(
          language: ReadingLanguage.english,
        );

        expect(_scriptureOf(fresh).reference, 'John 3:17');
        expect(_scriptureOf(fresh).isStale, isFalse);

        inner.next = const Left<Failure, ScriptureText>(offlineFailure);
        final Result<ScriptureText> cold = await persisted().todayScripture(
          language: ReadingLanguage.english,
        );
        expect(_scriptureOf(cold).reference, 'John 3:17');
        expect(_scriptureOf(cold).isStale, isFalse);
      },
    );

    test(
      'past midnight offline serves the stored copy flagged stale',
      () async {
        await persisted().todayScripture(language: ReadingLanguage.english);

        now = DateTime(2026, 12, 16, 9);
        inner.next = const Left<Failure, ScriptureText>(offlineFailure);
        final Result<ScriptureText> result = await persisted().todayScripture(
          language: ReadingLanguage.english,
        );

        expect(result.isRight(), isTrue);
        expect(_scriptureOf(result).verses, liveEnglishScripture.verses);
        expect(
          _scriptureOf(result).isStale,
          isTrue,
          reason: 'the reader is shown a notice, so the flag must be set',
        );
      },
    );

    test(
      'a forced read that fails still fails when a stored copy exists',
      () async {
        await persisted().todayScripture(language: ReadingLanguage.english);

        now = DateTime(2026, 12, 16, 9);
        inner.next = const Left<Failure, ScriptureText>(offlineFailure);
        final Result<ScriptureText> result = await persisted().todayScripture(
          language: ReadingLanguage.english,
          forceRefresh: true,
        );

        expect(
          result.isLeft(),
          isTrue,
          reason:
              'the refresh contract is unchanged: failure keeps whatever is '
              'on screen, and the stale fallback belongs to plain reads',
        );
      },
    );

    test('a successful submit clears the persisted copy', () async {
      await persisted().todayScripture(language: ReadingLanguage.english);
      expect(store.entries, isNotEmpty);

      await persisted().submitAnswer(
        readingId: 'r1',
        questionId: 'q1',
        answer: 'A',
      );

      expect(store.entries, isEmpty);
    });

    test('a 409 submit clears the persisted copy', () async {
      await persisted().todayScripture(language: ReadingLanguage.english);
      inner.submission = const Left<Failure, SubmitResult>(
        Failure(kind: FailureKind.conflict, message: 'already answered'),
      );

      await persisted().submitAnswer(
        readingId: 'r1',
        questionId: 'q1',
        answer: 'A',
      );

      expect(store.entries, isEmpty);
    });

    test('a failing disk write does not fail a successful read', () async {
      store.failWrites = true;

      final Result<ScriptureText> result = await persisted().todayScripture(
        language: ReadingLanguage.english,
      );

      expect(result.isRight(), isTrue);
      expect(_scriptureOf(result).verses, liveEnglishScripture.verses);
    });

    test('a failing disk read falls through to the network', () async {
      store.failReads = true;

      final Result<ScriptureText> result = await persisted().todayScripture(
        language: ReadingLanguage.english,
      );

      expect(result.isRight(), isTrue);
      expect(inner.calls, 1);
    });
  });
}

/// A network-shaped failure, shared so every row means the same thing by it.
const Failure offlineFailure = Failure(
  kind: FailureKind.network,
  message: 'Could not reach the server.',
);

ScriptureText _scriptureOf(Result<ScriptureText> result) => result.match(
  (Failure failure) => fail('expected a passage, got $failure'),
  (ScriptureText passage) => passage,
);

TodayReading _readingOf(Result<TodayReading> result) => result.match(
  (Failure failure) => fail('expected a reading, got $failure'),
  (TodayReading reading) => reading,
);

/// The inner port, with a call log and two switches: [next] is what a call
/// answers and [gate] makes the **next** call wait, which is how the
/// concurrency rows create a request that is genuinely in flight.
///
/// The gate is consumed by the first call that takes it, so a test that wants
/// two requests in flight sets it again — a gate that stayed armed would make a
/// later call silently return the earlier call's future, and the test would pass
/// for a reason it did not intend.
final class _ControlledReadingRepository implements ReadingRepository {
  /// What the next call answers. When `null`, the fake answers **the arm it was
  /// asked for** — a fake that answered one fixture for both languages would
  /// make "the AR entry is its own entry" unreachable however the cache
  /// behaved.
  Result<ScriptureText>? next;

  Result<SubmitResult> submission = const Right<Failure, SubmitResult>(
    contractSubmitAnswerFixture,
  );

  Completer<Result<ScriptureText>>? gate;

  int calls = 0;

  final List<ReadingLanguage> asked = <ReadingLanguage>[];

  final List<bool> forced = <bool>[];

  int submitCalls = 0;

  @override
  Future<Result<ScriptureText>> todayScripture({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) {
    calls++;
    asked.add(language);
    forced.add(forceRefresh);
    final Completer<Result<ScriptureText>>? waiting = gate;
    if (waiting != null) {
      gate = null;
      return waiting.future;
    }
    return Future<Result<ScriptureText>>.value(
      next ??
          Result<ScriptureText>.of(
            language == ReadingLanguage.arabic
                ? liveArabicScripture
                : liveEnglishScripture,
          ),
    );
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
    submitCalls++;
    return submission;
  }
}

/// The persisted copy behind `CachedReadingRepository`, held in a map so a
/// "cold start" is a second repository over the same store — which is the
/// shape a process restart has from the cache's side: empty memory, same disk.
final class _FakeReadingCacheLocalDataSource
    implements ReadingCacheLocalDataSource {
  final Map<ReadingLanguage, StoredPassage> entries =
      <ReadingLanguage, StoredPassage>{};

  bool failReads = false;

  bool failWrites = false;

  @override
  Future<StoredPassage?> read(ReadingLanguage language) async {
    if (failReads) throw StateError('disk read failed');
    return entries[language];
  }

  @override
  Future<void> write(
    ReadingLanguage language,
    ScriptureText passage,
    DateTime fetchedAt,
  ) async {
    if (failWrites) throw StateError('disk write failed');
    entries[language] = StoredPassage(passage: passage, fetchedAt: fetchedAt);
  }

  @override
  Future<void> clear() async {
    entries.clear();
  }
}
