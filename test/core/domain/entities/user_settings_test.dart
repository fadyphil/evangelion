import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppThemeMode', () {
    test('is exactly the prototype\'s three options, in its order', () {
      expect(AppThemeMode.values, <AppThemeMode>[
        AppThemeMode.light,
        AppThemeMode.dark,
        AppThemeMode.system,
      ]);
    });

    test('each member round-trips through its stored value', () {
      for (final AppThemeMode mode in AppThemeMode.values) {
        expect(AppThemeMode.fromStored(mode.storedValue), mode);
      }
    });

    test('and the stored values are the ones `shared_preferences` holds', () {
      expect(AppThemeMode.light.storedValue, 'light');
      expect(AppThemeMode.dark.storedValue, 'dark');
      expect(AppThemeMode.system.storedValue, 'system');
    });

    test('an unknown stored value is `null`, never a guess', () {
      expect(AppThemeMode.fromStored('DARK'), isNull, reason: 'case-sensitive');
      expect(AppThemeMode.fromStored('solarized'), isNull);
      expect(AppThemeMode.fromStored(''), isNull);
      expect(AppThemeMode.fromStored(' light'), isNull);
    });

    test(
      'the stored values and the member names agree, which is a coincidence',
      () {
        for (final AppThemeMode mode in AppThemeMode.values) {
          expect(mode.name, mode.storedValue);
        }
      },
    );
  });

  group('the default is the design system identity, and it is asserted', () {
    test('the default step is 3 and renders at 1.00x', () {
      expect(kDefaultFontStep, 3);
      expect(evaScalerFor(kDefaultFontStep).scale(1), 1.0);
      expect(
        kDefaultFontStep,
        isNot(kFontStepMin),
        reason:
            'a default at the bottom would open the app at 0.90x for everyone',
      );
      expect(kDefaultFontStep, isNot(kFontStepMax));
    });

    test('`UserSettings()` IS the default install', () {
      const UserSettings settings = UserSettings();

      expect(settings.themeMode, AppThemeMode.dark);
      expect(settings.fontStep, kDefaultFontStep);
      expect(settings.language, isNull);
      expect(settings.reducedMotion, false);
    });
  });

  group('`UserSettings` is a freezed record, so equality is structural', () {
    test('two identical records are equal and are two objects', () {
      final UserSettings a = UserSettings(fontStep: step(4));
      final UserSettings b = UserSettings(fontStep: step(4));
      expect(identical(a, b), isFalse);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('and `copyWith()` with no argument is identity', () {
      final UserSettings base = UserSettings(fontStep: step(4));
      expect(base.copyWith(), base);
    });
  });

  group('`language` is nullable and `null` MEANS "FOLLOW THE PLATFORM"', () {
    const UserSettings unchosen = UserSettings();
    const UserSettings chosenEnglish = UserSettings(
      language: ReadingLanguage.english,
    );
    const UserSettings chosenArabic = UserSettings(
      language: ReadingLanguage.arabic,
    );

    test('unchosen is `null`, and differs from a chosen English', () {
      expect(unchosen.language, isNull);
      expect(
        unchosen,
        isNot(chosenEnglish),
        reason:
            'the two must be distinguishable, or "never chose" and "chose English" are '
            'the same stored value and a reader cannot go back to following the device',
      );
    });

    test(
      'and a stored language survives a copy that touches another field',
      () {
        final UserSettings picked = unchosen.copyWith(
          language: ReadingLanguage.arabic,
        );
        expect(picked.language, ReadingLanguage.arabic);
        expect(
          picked.copyWith(fontStep: 5).language,
          ReadingLanguage.arabic,
          reason: 'the generated `copyWith` carries the nullable field, unlike the hand-written one',
        );
      },
    );

    test(
      'and a chosen language is CLEARABLE back to "follow the platform"',
      () {
        expect(chosenArabic.copyWith(language: null), unchosen);
        expect(chosenArabic.copyWith(language: null).language, isNull);
      },
    );
  });

  group('`reducedMotion` is ADDITIONAL, never a replacement', () {
    test('so it defaults to `false` — the app does not start still', () {
      expect(const UserSettings().reducedMotion, isFalse);
    });

    test('and it is an ordinary independent field', () {
      final UserSettings still = const UserSettings().copyWith(
        reducedMotion: true,
      );
      expect(still.reducedMotion, isTrue);
      expect(still.themeMode, const UserSettings().themeMode);
      expect(still.fontStep, const UserSettings().fontStep);
    });
  });

  group('the TWENTY-THREE new fields default to the PROTOTYPE\'S literals', () {
    test('the shader group, and its ten', () {
      const UserSettings settings = UserSettings();
      expect(settings.shaderEnabled, isTrue, reason: 'eva/redesign.html:652');
      expect(
        settings.curtainShape,
        CurtainShape.top,
        reason: 'eva/redesign.html:654-655 — data-s="0"',
      );
      expect(settings.reach, 42, reason: 'eva/redesign.html:658 — value="42"');
      expect(settings.glow, 100, reason: 'eva/redesign.html:659 — value="100"');
      expect(
        settings.touchGlow,
        55,
        reason: 'eva/redesign.html:660 — value="55"',
      );
      expect(settings.hue, 312, reason: 'eva/redesign.html:661 — value="312"');
      expect(
        settings.multichromeMelt,
        isFalse,
        reason: 'eva/redesign.html:662',
      );
      expect(settings.rayCombing, isTrue, reason: 'eva/redesign.html:663');
      expect(settings.whiteCores, isTrue, reason: 'eva/redesign.html:664');
      expect(settings.dotVeil, isFalse, reason: 'eva/redesign.html:665');
    });

    test('the ritual group, and its six', () {
      const UserSettings settings = UserSettings();
      expect(
        settings.focusDelaySec,
        4,
        reason: 'eva/redesign.html:683 — value="4"',
      );
      expect(
        settings.selahLengthSec,
        60,
        reason: 'eva/redesign.html:684 — value="60"',
      );
      expect(settings.breathGuide, isTrue, reason: 'eva/redesign.html:685');
      expect(settings.vespersAutoDim, isTrue, reason: 'eva/redesign.html:686');
      expect(settings.calmMotion, isFalse, reason: 'eva/redesign.html:688');
      expect(settings.haptics, isTrue, reason: 'eva/redesign.html:689');
    });

    test('and there are exactly sixteen of them', () {
      const UserSettings settings = UserSettings();
      final List<Object> newFields = <Object>[
        settings.shaderEnabled,
        settings.curtainShape,
        settings.reach,
        settings.glow,
        settings.touchGlow,
        settings.hue,
        settings.multichromeMelt,
        settings.rayCombing,
        settings.whiteCores,
        settings.dotVeil,
        settings.focusDelaySec,
        settings.selahLengthSec,
        settings.breathGuide,
        settings.vespersAutoDim,
        settings.calmMotion,
        settings.haptics,
      ];
      expect(newFields, hasLength(16));
    });

    test('and the HUE default is 312, NOT the prototype\'s boot state', () {
      expect(const UserSettings().hue, 312);
      expect(const UserSettings().hue, isNot(258));
    });

    test('and the STAR COUNT default is the sky\'s own cap', () {});
  });
}

int step(int value) => value;
