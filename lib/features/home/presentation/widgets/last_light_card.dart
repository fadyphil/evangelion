import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/home/presentation/home_l10n.dart';
import 'package:evangelion/features/home/presentation/widgets/card_washes.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/material.dart';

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

  /// Where `GET /streak`'s history is in its own lifecycle.
  ///
  /// **This card has a real empty state and a real loading state, and the two
  /// used to be one arm.** `LoadLastLight` documents `null` on the success arm as
  /// the prototype's own *"no light received yet"* (`redesign.html:1192-1197`) —
  /// the cohort has no scheduled reading on file — so `entry == null` is an
  /// **answer**. While the request is open the entry is also null, and the card
  /// told a reader the cohort had no light before the cohort had answered. The
  /// status is what tells the two apart, and it is the cubit's enum rather than a
  /// bool because a bool beside a nullable field makes "loading and empty at once"
  /// expressible.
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
        // **The wait, drawn as the line the answer will land on.** The eyebrow
        // keeps its place and the body is one full line plus a short second one,
        // which is the shape of `homeNoLight` and of `homeResumeHint` alike — so
        // neither answer has to move the card when it arrives.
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

  /// The eyebrow bone: the eyebrow is `monoCaps` 9.5px with tracking, so its
  /// glyph core is 9 tall. Wider than the verse card's because this eyebrow
  /// carries the reference after a middle dot.
  static const double eyebrowBoneWidth = 168;

  static const double eyebrowBoneHeight = 9;

  /// The body bone's height and the gap between its two lines.
  ///
  /// [emptySize] is 17 (20 on the Arabic arm) with a 1.6 line height — a 27px
  /// line box — and the bone is the text's own core at 14.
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
