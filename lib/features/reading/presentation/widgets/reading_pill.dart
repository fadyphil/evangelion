import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/features/reading/presentation/reading_l10n.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class ReadingPill extends StatelessWidget {
  const ReadingPill({
    required this.fontStep,
    required this.onFontStepChanged,
    required this.language,
    required this.onLanguageChanged,
    this.onListen,
    super.key,
  });

  final int fontStep;

  final ValueChanged<int> onFontStepChanged;

  final ReadingLanguage language;

  final ValueChanged<ReadingLanguage> onLanguageChanged;

  final VoidCallback? onListen;

  static const EdgeInsets margin = EdgeInsets.fromLTRB(18, 0, 18, 26);

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 10,
  );

  static const double radius = 999;

  static const double fillAlpha = 0.72;

  static const double gap = EvaSpacing.sm;

  static const double buttonSize = 11;

  static const FontWeight buttonWeight = FontWeight.w600;

  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 8,
  );

  static const double buttonRadius = 99;

  static const double buttonHoverAlpha = 0.06;

  static const double buttonPressedScale = 0.92;

  static const double segmentedWidth = 112;

  static const String languageLabelEnglish = 'EN';

  static const String languageLabelArabic = 'ع';

  static const String decreaseLabel = 'A−';

  static const String increaseLabel = 'A+';

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    return Padding(
      padding: margin,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(radius)),

          color: colors.canvas.withValues(alpha: fillAlpha),
          border: Border.all(color: colors.glassBorder),
        ),
        child: Row(
          children: <Widget>[
            _PillButton(
              label: decreaseLabel,
              semanticLabel: context.l10n.readingDecreaseFontSize,
              pressedScale: buttonPressedScale,
              onPressed: () => onFontStepChanged(fontStep - 1),
            ),
            const SizedBox(width: gap),
            _PillButton(
              label: increaseLabel,
              semanticLabel: context.l10n.readingIncreaseFontSize,
              pressedScale: buttonPressedScale,
              onPressed: () => onFontStepChanged(fontStep + 1),
            ),

            const Expanded(child: SizedBox.shrink()),

            SizedBox(
              width: segmentedWidth,
              child: SegmentedControl<ReadingLanguage>(
                values: const <ReadingLanguage>[
                  ReadingLanguage.english,
                  ReadingLanguage.arabic,
                ],
                selected: language,
                labelOf: (ReadingLanguage value) =>
                    value == ReadingLanguage.english
                    ? languageLabelEnglish
                    : languageLabelArabic,

                labelFamilyOf: (ReadingLanguage value) =>
                    value == ReadingLanguage.arabic
                    ? EvaTypography.arabicFamily
                    : EvaTypography.monoFamily,
                onChanged: onLanguageChanged,
              ),
            ),
            const Expanded(child: SizedBox.shrink()),

            _PillButton(
              label: context.l10n.readingListen,

              semanticLabel: onListen == null
                  ? context.l10n.listeningUnavailable(
                      context.l10n.readingUnavailableSuffix,
                    )
                  : context.l10n.readingListen,
              pressedScale: buttonPressedScale,
              onPressed: onListen,
            ),
          ],
        ),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({
    required this.label,
    required this.semanticLabel,
    required this.onPressed,
    required this.pressedScale,
  });

  final String label;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double pressedScale;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Container(
          padding: ReadingPill.buttonPadding,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(
              Radius.circular(ReadingPill.buttonRadius),
            ),
          ),
          child: Text(
            label,
            style: arabicAware(
              EvaTypography.textTheme(colors).bodyMedium!.copyWith(
                fontFamily: EvaTypography.monoFamily,
                fontSize: ReadingPill.buttonSize,
                fontWeight: ReadingPill.buttonWeight,
                color: onPressed == null ? colors.ink3 : colors.ink2,
              ),
              Directionality.of(context),
            ),
          ),
        ),
      ),
    );
  }
}
