import 'dart:convert';

import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/features/reading/data/datasources/reading_cache_local_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/home_harness.dart';

/// `SharedPreferencesReadingCacheLocalDataSource` — the persisted copy behind
/// `CachedReadingRepository`.
///
/// What is pinned here is the **round trip and the miss**: a passage written
/// comes back equal (verses, questions, options and all), another arm's
/// entry is its own entry, and anything unreadable — no entry, corrupt JSON,
/// an envelope from a version this build does not write — reads as a miss
/// rather than throwing into a repository read.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferencesReadingCacheLocalDataSource dataSource;
  final DateTime fetchedAt = DateTime(2026, 12, 15, 9, 30);

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    dataSource = SharedPreferencesReadingCacheLocalDataSource.over(
      SharedPreferences.getInstance(),
    );
  });

  test('a written passage comes back equal, fetch time included', () async {
    await dataSource.write(
      ReadingLanguage.english,
      liveEnglishScripture,
      fetchedAt,
    );

    final StoredPassage? stored = await dataSource.read(
      ReadingLanguage.english,
    );

    expect(stored, isNotNull);
    expect(stored!.passage, liveEnglishScripture);
    expect(stored.fetchedAt, fetchedAt);
    expect(stored.passage.isStale, isFalse);
  });

  test('each arm is its own entry', () async {
    await dataSource.write(
      ReadingLanguage.english,
      liveEnglishScripture,
      fetchedAt,
    );
    await dataSource.write(
      ReadingLanguage.arabic,
      liveArabicScripture,
      fetchedAt,
    );

    expect(
      (await dataSource.read(ReadingLanguage.english))!.passage.language,
      ReadingLanguage.english,
    );
    expect(
      (await dataSource.read(ReadingLanguage.arabic))!.passage.language,
      ReadingLanguage.arabic,
    );
  });

  test('nothing stored is a miss, not an error', () async {
    expect(await dataSource.read(ReadingLanguage.english), isNull);
  });

  test('corrupt stored text is a miss, not an error', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'readingCache.en.v1': 'not json{',
    });

    expect(await dataSource.read(ReadingLanguage.english), isNull);
  });

  test('an envelope from another version is a miss', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'readingCache.en.v1': jsonEncode(<String, Object?>{
        'v': 2,
        'fetchedAt': fetchedAt.millisecondsSinceEpoch,
        'passage': <String, Object?>{},
      }),
    });

    expect(await dataSource.read(ReadingLanguage.english), isNull);
  });

  test('clear removes every arm', () async {
    await dataSource.write(
      ReadingLanguage.english,
      liveEnglishScripture,
      fetchedAt,
    );
    await dataSource.write(
      ReadingLanguage.arabic,
      liveArabicScripture,
      fetchedAt,
    );

    await dataSource.clear();

    expect(await dataSource.read(ReadingLanguage.english), isNull);
    expect(await dataSource.read(ReadingLanguage.arabic), isNull);
  });
}
