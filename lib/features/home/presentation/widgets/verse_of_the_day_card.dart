import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/features/home/presentation/home_l10n.dart';
import 'package:evangelion/features/home/presentation/widgets/card_washes.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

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

  static const double eyebrowBoneWidth = 132;

  static const double eyebrowBoneHeight = 9;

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
