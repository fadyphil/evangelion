import 'dart:io';

import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/core/domain/repositories/settings_repository.dart';
import 'package:evangelion/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:evangelion/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

SettingsLocalDataSource unreachableStore() {
  final SettingsLocalDataSource store = SettingsLocalDataSource.over(
    Future<SharedPreferences>.error(
      MissingPluginException('no shared_preferences implementation'),
    ),
  );
  addTearDown(store.resetForTest);
  return store;
}

UserSettings unwrap(Result<UserSettings> result) => switch (result) {
  Right<Failure, UserSettings>(:final UserSettings value) => value,
  Left<Failure, UserSettings>(value: final failure) => throw StateError(
    'expected a success and got ${failure.kind}',
  ),
};

String _constantFor(String key) => switch (key) {
  kThemeModeKey => 'kThemeModeKey',
  kFontStepKey => 'kFontStepKey',
  kLanguageKey => 'kLanguageKey',
  kReducedMotionKey => 'kReducedMotionKey',
  kVeilWitnessesKey => 'kVeilWitnessesKey',
  kShowPodiumKey => 'kShowPodiumKey',
  kShaderEnabledKey => 'kShaderEnabledKey',
  kCurtainShapeKey => 'kCurtainShapeKey',
  kReachKey => 'kReachKey',
  kGlowKey => 'kGlowKey',
  kTouchGlowKey => 'kTouchGlowKey',
  kHueKey => 'kHueKey',
  kMultichromeMeltKey => 'kMultichromeMeltKey',
  kRayCombingKey => 'kRayCombingKey',
  kWhiteCoresKey => 'kWhiteCoresKey',
  kDotVeilKey => 'kDotVeilKey',
  kFocusDelaySecKey => 'kFocusDelaySecKey',
  kSelahLengthSecKey => 'kSelahLengthSecKey',
  kBreathGuideKey => 'kBreathGuideKey',
  kVespersAutoDimKey => 'kVespersAutoDimKey',
  kCalmMotionKey => 'kCalmMotionKey',
  kHapticsKey => 'kHapticsKey',
  final String other => throw ArgumentError.value(
    other,
    'key',
    'an undeclared preferences key',
  ),
};

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  SettingsLocalDataSource freshStore() {
    final SettingsLocalDataSource store = SettingsLocalDataSource();
    addTearDown(store.resetForTest);
    return store;
  }

  Future<Result<UserSettings>> loadThroughFreshStore() =>
      SettingsRepositoryImpl(freshStore()).load();

  group('the default install', () {
    test('an empty store IS `UserSettings()`, field for field', () async {
      expect(unwrap(await loadThroughFreshStore()), const UserSettings());
    });

    test(
      'and the default is DARK, step 3, no language, motion on, unveiled',
      () async {
        const UserSettings defaults = UserSettings();
        expect(defaults.themeMode, AppThemeMode.dark);
        expect(defaults.fontStep, kDefaultFontStep);
        expect(defaults.fontStep, 3);
        expect(evaScalerFor(defaults.fontStep).scale(1), 1.0);
        expect(
          defaults.language,
          isNull,
          reason: 'null is "follow the platform"',
        );
        expect(defaults.reducedMotion, isFalse);
        expect(defaults.veilWitnesses, isFalse);
        expect(defaults.showPodium, isTrue);
      },
    );
  });

  group('a written setting survives a re-read — the plan requirement', () {
    const List<({String field, UserSettings value})> cases =
        <({String field, UserSettings value})>[
          (
            field: 'themeMode',
            value: UserSettings(themeMode: AppThemeMode.light),
          ),
          (field: 'fontStep', value: UserSettings(fontStep: 5)),
          (
            field: 'language',
            value: UserSettings(language: ReadingLanguage.arabic),
          ),
          (field: 'reducedMotion', value: UserSettings(reducedMotion: true)),
          (field: 'veilWitnesses', value: UserSettings(veilWitnesses: true)),
          (field: 'showPodium', value: UserSettings(showPodium: false)),
        ];

    for (final ({String field, UserSettings value}) entry in cases) {
      test(
        '${entry.field} survives, read back through a SECOND store',
        () async {
          final Result<UserSettings> saved = await SettingsRepositoryImpl(
            freshStore(),
          ).save(entry.value);
          expect(
            saved.isRight(),
            isTrue,
            reason: 'the write itself must succeed',
          );

          expect(
            unwrap(await loadThroughFreshStore()),
            entry.value,
            reason:
                'every other field is at its default and this one is not, so this case '
                'cannot pass on the strength of the other three',
          );
        },
      );
    }

    test('and a whole non-default record round-trips as one value', () async {
      const UserSettings everything = UserSettings(
        themeMode: AppThemeMode.system,
        fontStep: 1,
        language: ReadingLanguage.arabic,
        reducedMotion: true,
        veilWitnesses: true,
        showPodium: false,
      );
      await SettingsRepositoryImpl(freshStore()).save(everything);

      expect(unwrap(await loadThroughFreshStore()), everything);
    });

    test('and a second write REPLACES rather than merging', () async {
      final SettingsRepository writer = SettingsRepositoryImpl(freshStore());
      await writer.save(
        const UserSettings(
          themeMode: AppThemeMode.light,
          fontStep: 5,
          language: ReadingLanguage.arabic,
          reducedMotion: true,
          veilWitnesses: true,
          showPodium: false,
        ),
      );
      await writer.save(const UserSettings(themeMode: AppThemeMode.system));

      final UserSettings after = unwrap(await loadThroughFreshStore());
      expect(after.themeMode, AppThemeMode.system);
      expect(
        after.fontStep,
        kDefaultFontStep,
        reason:
            'a merge would leave 5. The store is written field by field and the '
            'entity is replaced whole, so this is a real assertion about write.',
      );
      expect(
        after.language,
        isNull,
        reason:
            'and `language` is REMOVED rather than written empty — see '
            '`SettingsLocalDataSource.write` on why a removal and not an empty string',
      );
    });
  });

  group('an UNREADABLE value is a default, not a failure', () {
    test('an unknown theme-mode string falls back to dark', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kThemeModeKey: 'DARK',
      });
      expect(
        unwrap(await loadThroughFreshStore()).themeMode,
        AppThemeMode.dark,
      );
    });

    test(
      'a font step outside the table is read AS STORED — the cubit clamps it',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          kFontStepKey: 99,
        });
        final UserSettings settings = unwrap(await loadThroughFreshStore());
        expect(settings.fontStep, 99);
        expect(
          clampFontStep(settings.fontStep),
          kFontStepMax,
          reason:
              'and the design-system boundary agrees it is out of the table',
        );
      },
    );

    test('a language code this build does not have is `null`, not english', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kLanguageKey: 'fr',
      });
      expect(
        unwrap(await loadThroughFreshStore()).language,
        isNull,
        reason:
            '`null` means "follow the platform", which is a defensible answer; '
            'defaulting to English would silently override a device that says '
            'otherwise',
      );
    });

    test('a key of the WRONG TYPE is a default too', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kFontStepKey: 'five',
      });
      expect(unwrap(await loadThroughFreshStore()).fontStep, kDefaultFontStep);
    });

    test('and a half-written store keeps what it has', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        kThemeModeKey: 'light',
      });
      final UserSettings settings = unwrap(await loadThroughFreshStore());
      expect(settings.themeMode, AppThemeMode.light);
      expect(settings.fontStep, kDefaultFontStep);
      expect(settings.language, isNull);
      expect(settings.reducedMotion, isFalse);
    });
  });

  group('the raw keys are namespaced, and the file declares all of them', () {
    const List<String> keys = <String>[
      kThemeModeKey,
      kFontStepKey,
      kLanguageKey,
      kReducedMotionKey,
      kVeilWitnessesKey,
      kShowPodiumKey,
      kShaderEnabledKey,
      kCurtainShapeKey,
      kReachKey,
      kGlowKey,
      kTouchGlowKey,
      kHueKey,
      kMultichromeMeltKey,
      kRayCombingKey,
      kWhiteCoresKey,
      kDotVeilKey,
      kFocusDelaySecKey,
      kSelahLengthSecKey,
      kBreathGuideKey,
      kVespersAutoDimKey,
      kCalmMotionKey,
      kHapticsKey,
    ];

    test('they are distinct and `eva.`-prefixed', () {
      expect(keys.toSet(), hasLength(29));
      for (final String key in keys) {
        expect(key, startsWith('eva.'), reason: '$key must be namespaced');
      }
    });

    test('and the file that writes them declares all of them', () {
      final String source = File(
        'lib/features/settings/data/datasources/settings_local_data_source.dart',
      ).readAsStringSync();

      for (final String key in keys) {
        final String name = key.split('.').last;
        expect(
          source,
          contains('const String ${_constantFor(key)} ='),
          reason:
              '`$key` must be declared as a named constant in the file that writes it',
        );
        expect(
          source,
          contains("'$key'"),
          reason: 'and the constant must carry the key it is named for',
        );
        expect(name, isNotEmpty);
      }
    });
  });

  group('the port never throws, and reports what it persisted', () {
    test(
      '`save` returns the stored value, so a normalising store is visible',
      () async {
        const UserSettings value = UserSettings(fontStep: 4);
        final Result<UserSettings> saved = await SettingsRepositoryImpl(
          freshStore(),
        ).save(value);
        expect(unwrap(saved), value);
      },
    );

    test('an unreachable store is a TYPED failure on the READ arm', () async {
      final Result<UserSettings> loaded = await SettingsRepositoryImpl(
        unreachableStore(),
      ).load();

      expect(
        loaded.isLeft(),
        isTrue,
        reason: 'a store that cannot be read must not be an exception',
      );
      expect(loaded, isA<Left<Failure, UserSettings>>());
      final Failure failure = (loaded as Left<Failure, UserSettings>).value;
      expect(
        failure.kind,
        FailureKind.storage,
        reason:
            'and `storage` is a kind of its own rather than `network`: no request was '
            'made and no stored value was unreadable',
      );
      expect(failure.message, contains('preferences'));
    });

    test(
      'and on the WRITE arm, which is a second `try` and a real cost',
      () async {
        final Result<UserSettings> saved = await SettingsRepositoryImpl(
          unreachableStore(),
        ).save(const UserSettings(fontStep: 4));

        expect(saved.isLeft(), isTrue);
        expect(
          (saved as Left<Failure, UserSettings>).value.kind,
          FailureKind.storage,
        );
      },
    );
  });
}
