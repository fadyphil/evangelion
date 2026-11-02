import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/features/home/presentation/home_l10n.dart';
import 'package:evangelion/features/home/presentation/widgets/card_washes.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/material.dart';

class VerseOfTheDayCard extends StatelessWidget {
  const VerseOfTheDayCard({
    required this.reading,
    required this.failureMessage,
    required this.retryLabel,
    required this.onRetry,
    required this.onOpen,
    super.key,
  });

  final TodayReading? reading;

  final String? failureMessage;

  final String retryLabel;

  final VoidCallback? onRetry;

  final VoidCallback? onOpen;

  static const double radius = EvaRadii.heroPanel;

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: EvaSpacing.xl,
    vertical: 22,
  );

  static const int washArgb = homeVotdWashArgb;

  static const double verseGap = 10;

  static const double verseSize = 19;

  static const double verseSizeArabic = 20;

  static const double verseHeight = 1.6;

  static const double verseHeightArabic = 1.9;

  /// The eyebrow bone's height, and a width that holds *verse of the day*.
  ///
  /// The eyebrow is `monoCaps` at 9.5px with tracking, so its live box is about
  /// 12 tall. The bone is the glyph core rather than the line box, the same
  /// convention [EvaSkeleton.lineHeight] records.
  static const double eyebrowBoneWidth = 132;

  static const double eyebrowBoneHeight = 9;

  /// The verse bone's height, and the gap between the two lines of it.
  ///
  /// [verseSize] is 19 with a [verseHeight] of 1.6 — a 30px line box — and the
  /// bone is the text's own core at 15, which is what makes the silhouette read
  /// as a line of scripture rather than as a loading bar.
  static const double verseBoneHeight = 15;

  static const double verseBoneGap = 9;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TodayReading? today = reading;
    final String? failure = failureMessage;

    return GlassSurface(
      radius: radius,
      padding: padding,
      bloomColor: homeCardWash(washArgb),
      onTap: today == null ? null : onOpen,

      semanticLabel: today == null ? null : '',
      child: switch ((failure, today)) {
        (final String message, null) => ErrorView(
          message: message,
          retryLabel: retryLabel,
          retryFamily: strings.retryLabelFamily,
          onRetry: onRetry,
        ),

        // **The wait, and it is the card's own shape.**
        //
        // This arm used to render an eyebrow and a `Text('')` — an empty card
        // that was indistinguishable from a card with no verse in it. The card
        // has exactly three states and its two nullable inputs already name all
        // three: a failure, an answer, and *neither yet*. So the arm that drew
        // nothing is the loading arm, and it draws the eyebrow and two lines of
        // verse at the sizes the answer will occupy.
        (null, null) => EvaSkeleton(
          label: strings.homeVerseLoading,
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: EvaBoneLine(
                  width: eyebrowBoneWidth,
                  height: eyebrowBoneHeight,
                ),
              ),
              SizedBox(height: verseGap),
              EvaBoneLine(height: verseBoneHeight),
              SizedBox(height: verseBoneGap),
              FractionallySizedBox(
                widthFactor: 0.62,
                alignment: AlignmentDirectional.centerStart,
                child: EvaBoneLine(height: verseBoneHeight),
              ),
            ],
          ),
        ),

        (_, final TodayReading value) => _content(
          context,
          colors,
          strings,
          value,
        ),
      },
    );
  }

  Widget _eyebrow(
    BuildContext context,
    EvaColors colors,
    String label,
    String? reference,
  ) {
    final TextDirection direction = Directionality.of(context);

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: reference == null ? label : '$label · ',
            style: TextStyle(color: colors.ink2),
          ),
          if (reference != null)
            TextSpan(
              text: reference,

              style: TextStyle(
                color: colors.ember,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
      style: arabicAware(
        EvaTypography.monoCaps(colors).copyWith(color: colors.ink2),
        direction,
      ).copyWith(letterSpacing: direction == TextDirection.rtl ? 0 : 0.16),
    );
  }

  Widget _content(
    BuildContext context,
    EvaColors colors,
    AppLocalizations strings,
    TodayReading today,
  ) {
    final TextDirection direction = Directionality.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _eyebrow(
          context,
          colors,
          monoCapsText(strings.homeVerseOfTheDay, direction),

          monoCapsText(today.reference, direction),
        ),
        const SizedBox(height: verseGap),
        Text(
          today.firstVerseText,

          style: arabicAware(
            EvaTypography.scriptureLatin(colors).copyWith(
              fontSize: direction == TextDirection.rtl
                  ? verseSizeArabic
                  : verseSize,
              height: direction == TextDirection.rtl
                  ? verseHeightArabic
                  : verseHeight,
              color: colors.ink,
            ),
            direction,
          ),
        ),
      ],
    );
  }
}
