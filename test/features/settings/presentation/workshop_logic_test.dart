import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/features/settings/presentation/workshop_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('`daylightOnFor` — the narrowing of a three-state field', () {
    test('light is on', () {
      expect(daylightOnFor(AppThemeMode.light), isTrue);
    });

    test('dark is off', () {
      expect(daylightOnFor(AppThemeMode.dark), isFalse);
    });

    test('system renders off, and the narrowing is not a write', () {
      expect(daylightOnFor(AppThemeMode.system), isFalse);
    });

    test('no stored mode renders the switch on except `light`', () {
      for (final AppThemeMode mode in AppThemeMode.values) {
        expect(
          daylightOnFor(mode),
          mode == AppThemeMode.light,
          reason: 'AppThemeMode.$mode',
        );
      }
    });
  });

  group('`previewTextFor` — the preview line', () {
    test('the English arm reads the English line', () {
      expect(previewTextFor(isArabic: false), 'The Lord is my shepherd…');
    });

    test('the Arabic arm reads the Arabic line', () {
      expect(previewTextFor(isArabic: true), 'الرب راعي…');
    });

    test('the two arms are not the same string', () {
      expect(
        previewTextFor(isArabic: false),
        isNot(previewTextFor(isArabic: true)),
      );
    });
  });

  group('the restore action', () {
    test('the glyph is U+21BA', () {
      expect(kRestoreGlyph, '↺');
      expect(kRestoreGlyph.runes.single, 0x21BA);
    });

    test('the toast lives for 1800ms', () {
      expect(kRestoreToastDuration, const Duration(milliseconds: 1800));
    });
  });

  group('the About group\'s values', () {
    test('the Shaders row carries the prototype\'s literal', () {
      expect(kShadersVersion, 'aurora.frag v8');
    });

    test('the Tokens row carries the prototype\'s literal', () {
      expect(kTokensVersion, 'lumen v1.2');
    });
  });
}
