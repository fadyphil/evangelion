import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/home/presentation/home_l10n.dart';
import 'package:evangelion/features/home/presentation/widgets/card_washes.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class LastLightCard extends StatelessWidget {
  const LastLightCard({
    required this.status,
    required this.entry,
    required this.failureMessage,
    required this.retryLabel,
    required this.onRetry,
    required this.onOpen,
    super.key,
  });

  final HomeSectionStatus status;

  final StreakHistoryEntry? entry;

  final String? failureMessage;

  final String retryLabel;

  final VoidCallback? onRetry;

  final VoidCallback? onOpen;

  static const double radius = EvaRadii.heroPanel;

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: EvaSpacing.xl,
    vertical: 22,
  );

  static const int washArgb = homeLastLightWashArgb;

  static const double hintGap = 8;

  static const double emptySize = 17;

  static const double emptySizeArabic = 20;

  static const double emptyHeight = 1.6;

  static const double emptyHeightArabic = 1.9;

  static String referenceFor(
    StreakHistoryEntry entry,
    TextDirection direction,
  ) => direction == TextDirection.rtl ? entry.referenceAr : entry.referenceEn;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    final StreakHistoryEntry? last = entry;
    final String? failure = failureMessage;

    return GlassSurface(
      radius: radius,
      padding: padding,
      bloomColor: homeCardWash(washArgb),
      seam: false,
      onTap: last == null ? null : onOpen,

      semanticLabel: last == null ? null : '',
      child: switch ((failure, status, last)) {
        (final String message, _, _) => ErrorView(
          message: message,
          retryLabel: retryLabel,
          retryFamily: strings.retryLabelFamily,
          onRetry: onRetry,
        ),

        (null, HomeSectionStatus.loading, _) => EvaSkeleton(
          label: strings.homeLastLightLoading,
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
              SizedBox(height: verseOfTheDayGap),
              EvaBoneLine(height: bodyBoneHeight),
              SizedBox(height: bodyBoneGap),
              FractionallySizedBox(
                widthFactor: 0.58,
                alignment: AlignmentDirectional.centerStart,
                child: EvaBoneLine(height: bodyBoneHeight),
              ),
            ],
          ),
        ),
        (null, _, null) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _eyebrow(
              context,
              colors,
              monoCapsText(strings.homeLastLight, direction),
              monoCapsText(strings.homeNoLightRef, direction),
            ),
            const SizedBox(height: verseOfTheDayGap),
            Text(
              strings.homeNoLight,
              style: arabicAware(
                EvaTypography.scriptureLatin(colors).copyWith(
                  fontSize: direction == TextDirection.rtl
                      ? emptySizeArabic
                      : emptySize,
                  height: direction == TextDirection.rtl
                      ? emptyHeightArabic
                      : emptyHeight,

                  color: colors.ink2,
                ),
                direction,
              ),
            ),
          ],
        ),
        (null, _, final StreakHistoryEntry value) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _eyebrow(
              context,
              colors,
              monoCapsText(strings.homeLastLight, direction),
              monoCapsText(referenceFor(value, direction), direction),
            ),
            const SizedBox(height: hintGap),
            Text(
              monoCapsText(strings.homeResumeHint, direction),
              style: arabicAware(
                EvaTypography.monoCaps(colors).copyWith(
                  letterSpacing: direction == TextDirection.rtl ? 0 : 0.16,

                  color: colors.ink2,
                ),
                direction,
              ),
            ),
          ],
        ),
      },
    );
  }

  static const double verseOfTheDayGap = 10;

  static const double eyebrowBoneWidth = 168;

  static const double eyebrowBoneHeight = 9;

  static const double bodyBoneHeight = 14;

  static const double bodyBoneGap = 8;

  Widget _eyebrow(
    BuildContext context,
    EvaColors colors,
    String label,
    String value,
  ) {
    final TextDirection direction = Directionality.of(context);

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: '$label · ',
            style: TextStyle(color: colors.ink2),
          ),
          TextSpan(
            text: value,
            style: TextStyle(color: colors.ember, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      style: arabicAware(
        EvaTypography.monoCaps(colors).copyWith(color: colors.ink2),
        direction,
      ).copyWith(letterSpacing: direction == TextDirection.rtl ? 0 : 0.16),
    );
  }
}
