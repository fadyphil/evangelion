import 'package:evangelion/core/design_system/tokens/eva_colors.dart';
import 'package:flutter/material.dart';

abstract final class EvaTypography {
  static const String displayFamily = 'EBGaramond';

  static const String scriptureFamily = 'EBGaramond';

  static const String arabicFamily = 'Amiri';

  static const String uiArabicFamily = 'IBMPlexSansArabic';

  static const String uiFamily = 'Inter';

  static const String monoFamily = 'JetBrainsMono';

  static final TextTheme _geometry = Typography.material2021().englishLike;

  static TextTheme textTheme(EvaColors colors) {
    final TextTheme base = _geometry.apply(
      displayColor: colors.ink,
      bodyColor: colors.ink,
    );

    TextStyle? serif(TextStyle? style) =>
        style?.copyWith(fontFamily: displayFamily);
    TextStyle? ui(TextStyle? style) => style?.copyWith(fontFamily: uiFamily);

    return base.copyWith(
      displayLarge: serif(base.displayLarge),
      displayMedium: serif(base.displayMedium),
      displaySmall: serif(base.displaySmall),
      headlineLarge: serif(base.headlineLarge),
      headlineMedium: serif(base.headlineMedium),
      headlineSmall: serif(base.headlineSmall),

      titleLarge: ui(base.titleLarge),
      titleMedium: ui(base.titleMedium),
      titleSmall: ui(base.titleSmall),
      bodyLarge: ui(base.bodyLarge),
      bodyMedium: ui(base.bodyMedium),
      bodySmall: ui(base.bodySmall),
      labelLarge: ui(base.labelLarge),
      labelMedium: ui(base.labelMedium),
      labelSmall: ui(base.labelSmall),
    );
  }

  static TextStyle scriptureLatin(EvaColors colors) =>
      textTheme(colors).bodyLarge!.copyWith(fontFamily: scriptureFamily);

  static TextStyle scriptureArabic(EvaColors colors) =>
      textTheme(colors).bodyLarge!.copyWith(fontFamily: arabicFamily);

  static TextStyle monoCaps(EvaColors colors) =>
      textTheme(colors).labelMedium!.copyWith(fontFamily: monoFamily);
}

String monoCapsText(String text, TextDirection direction) =>
    direction == TextDirection.ltr ? text.toUpperCase() : text;

String arabicAwareFamily(TextDirection direction, String latin) =>
    direction == TextDirection.rtl ? EvaTypography.arabicFamily : latin;

TextStyle arabicAware(TextStyle style, TextDirection direction) =>
    direction == TextDirection.rtl
    ? style.copyWith(fontFamily: EvaTypography.arabicFamily)
    : style;

TextScaler evaScalerFor(int step) => switch (step) {
  1 => const TextScaler.linear(0.90),
  2 => const TextScaler.linear(0.95),
  3 => const TextScaler.linear(1.00),
  4 => const TextScaler.linear(1.10),
  _ => const TextScaler.linear(1.22),
};
