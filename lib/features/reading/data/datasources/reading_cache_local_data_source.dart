import 'dart:convert';

import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/features/reading/data/mappers/cached_passage_mapper.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One persisted passage and when it was fetched.
///
/// The fetch time is stored beside the passage because the cache's expiry —
/// "today's copy, or yesterday's flagged stale" — is a question about *when
/// this was fetched*, and `ScriptureText.scheduledDate` cannot answer it (see
/// `CachedReadingRepository`'s doc on the seeded backend row).
final class StoredPassage {
  const StoredPassage({required this.passage, required this.fetchedAt});

  final ScriptureText passage;

  final DateTime fetchedAt;
}

/// The persisted copy behind `CachedReadingRepository`: one entry per arm,
/// overwritten by every successful fetch and dropped by every invalidation.
///
/// Implementations answer `null` for **anything unreadable** — nothing
/// stored, corrupt encoding, an envelope version this build did not write.
/// A cache read must never fail a reading: `null` means "ask the network",
/// which is what an absent cache does anyway.
abstract interface class ReadingCacheLocalDataSource {
  Future<StoredPassage?> read(ReadingLanguage language);

  Future<void> write(
    ReadingLanguage language,
    ScriptureText passage,
    DateTime fetchedAt,
  );

  Future<void> clear();
}

/// [ReadingCacheLocalDataSource] over `SharedPreferences` — the store the
/// settings already use (`settings_local_data_source.dart`), and all the
/// persistence one passage per arm needs: a JSON string apiece.
///
/// The store is injectable (`over`) so tests drive a mock instance instead of
/// the platform channel, for `SettingsLocalDataSource.over`'s reason.
final class SharedPreferencesReadingCacheLocalDataSource
    implements ReadingCacheLocalDataSource {
  SharedPreferencesReadingCacheLocalDataSource();

  SharedPreferencesReadingCacheLocalDataSource.over(
    Future<SharedPreferences> preferences,
  ) : _store = preferences;

  Future<SharedPreferences>? _store;

  /// Envelope version. Bump when the stored shape changes incompatibly;
  /// readers treat any other version as a miss rather than guessing.
  static const int _envelopeVersion = 1;

  static String _keyFor(ReadingLanguage language) =>
      'readingCache.${language.code}.v$_envelopeVersion';

  @override
  Future<StoredPassage?> read(ReadingLanguage language) async {
    final SharedPreferences preferences = await _preferences;
    final String? raw = preferences.getString(_keyFor(language));
    if (raw == null) return null;

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (decoded is! Map<Object?, Object?>) return null;
    if (decoded['v'] != _envelopeVersion) return null;

    final Object? fetchedAtMs = decoded['fetchedAt'];
    if (fetchedAtMs is! num) return null;

    final ScriptureText? passage = cachedPassageFromMap(decoded['passage']);
    if (passage == null) return null;

    return StoredPassage(
      passage: passage,
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(fetchedAtMs.toInt()),
    );
  }

  @override
  Future<void> write(
    ReadingLanguage language,
    ScriptureText passage,
    DateTime fetchedAt,
  ) async {
    final SharedPreferences preferences = await _preferences;
    await preferences.setString(
      _keyFor(language),
      jsonEncode(<String, Object?>{
        'v': _envelopeVersion,
        'fetchedAt': fetchedAt.millisecondsSinceEpoch,
        'passage': cachedPassageToMap(passage),
      }),
    );
  }

  @override
  Future<void> clear() async {
    final SharedPreferences preferences = await _preferences;
    for (final ReadingLanguage language in ReadingLanguage.values) {
      await preferences.remove(_keyFor(language));
    }
  }

  Future<SharedPreferences> get _preferences =>
      _store ??= SharedPreferences.getInstance();
}
