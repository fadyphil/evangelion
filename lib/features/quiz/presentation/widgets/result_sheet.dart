import 'package:evangelion/app/settings_handle.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/ritual_haptic.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/features/quiz/presentation/result_l10n.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

class ResultSheet extends StatelessWidget {
  const ResultSheet({
    required this.result,
    required this.onReflectAgain,
    required this.onBackHome,
    super.key,
  });

  final SubmitResult result;

  final VoidCallback onReflectAgain;

  final VoidCallback onBackHome;

  static const double widthFactor = 0.82;

  static const double radius = EvaRadii.glassForm;

  static const EdgeInsets padding = EdgeInsets.fromLTRB(28, 34, 28, 34);

  static const double darkFillAlpha = 0.94;

  static const double lightFillAlpha = 0.95;

  static const double darkVeilAlpha = 0.55;

  static const double lightVeilAlpha = 0.25;

  static const double enterScale = 0.9;

  static const Duration enterDuration = Duration(milliseconds: 500);

  static const Duration veilDuration = Duration(milliseconds: 400);

  static const double outerMargin = EvaSpacing.lg;

  static const double burstSize = 100;

  static const double burstGap = 22;

  static const double burstGlowBlur = 36;

  static const double burstGlowAlpha = 0.55;

  static const double scoreFontSize = 68;

  static const double scoreLetterSpacing = -0.02 * scoreFontSize;

  static const double denominatorFontSize = 42;

  static const double scoreGap = EvaSpacing.md;

  static const double messageGap = EvaSpacing.xxl;

  static const double messageMaxWidth = 260;

  static const EdgeInsets pillPadding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: EvaSpacing.sm,
  );

  static const double pillGap = EvaSpacing.sm;

  static const double darkPillAlpha = 0.12;
  static const double lightPillAlpha = 0.1;

  static const double pillBorderAlpha = 0.28;

  static const double pillGlowBlur = 24;
  static const double pillGlowAlpha = 0.22;

  static const double statGap = 10;

  static const double statGapBottom = 32;

  static const double buttonGap = EvaSpacing.md;

  static const double pillFlameWidth = 14;
  static const double pillFlameHeight = 18;

  static Color veilTint(BuildContext context) {
    final EvaColors colors = context.colors;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return colors.glassShadow.withValues(
      alpha: dark ? darkVeilAlpha : lightVeilAlpha,
    );
  }

  static Future<ResultSheetAction?> show(
    BuildContext context, {
    required ResultSheet card,
  }) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);

    fireRitualHaptic(
      RitualHaptic.resultsShown,
      enabled: ritualHapticsEnabled(),
    );
    return showGeneralDialog<ResultSheetAction>(
      context: context,
      barrierColor: veilTint(context),
      barrierDismissible: true,

      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,

      transitionDuration: reduced ? Duration.zero : veilDuration,
      pageBuilder: (
        BuildContext dialogContext,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
      ) => card,

      transitionBuilder: (
        BuildContext context,
        Animation<double> animation,
        Animation<double> secondaryAnimation,
        Widget child,
      ) => FadeTransition(opacity: animation, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final Size surface = MediaQuery.sizeOf(context);

    final double safeHeight =
        surface.height - MediaQuery.paddingOf(context).vertical;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(ResultSheet.outerMargin),
        child: Align(
          child: FractionallySizedBox(
            widthFactor: ResultSheet.widthFactor,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: enterScale, end: 1),
              duration: reduced ? Duration.zero : ResultSheet.enterDuration,
              curve: EvaMotion.achievementCurve,
              builder: (BuildContext context, double scale, Widget? child) =>
                  Transform.scale(scale: scale, child: child),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: safeHeight - ResultSheet.outerMargin * 2,
                ),
                child: _card(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final EvaColors colors = context.colors;
    final bool dark = Theme.of(context).brightness == Brightness.dark;

    final Widget cardContent = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.withValues(
          alpha: dark ? ResultSheet.darkFillAlpha : ResultSheet.lightFillAlpha,
        ),
        borderRadius: BorderRadius.circular(ResultSheet.radius),

        border: Border.all(color: colors.glassBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(ResultSheet.radius),
        child: SingleChildScrollView(
          child: Padding(padding: ResultSheet.padding, child: _body(context)),
        ),
      ),
    );

    if (MediaQuery.disableAnimationsOf(context)) return cardContent;

    final Widget animatedCard = cardContent
        .animate()
        .fadeIn(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        )
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1.0, 1.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
    if (!result.isCorrect) {
      return animatedCard.animate().shake(
        duration: const Duration(milliseconds: 500),
        hz: 4,
        curve: Curves.easeInOut,
      );
    }
    return animatedCard.animate().fadeIn(
      duration: const Duration(milliseconds: 400),
      delay: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
    );
  }

  Widget _body(BuildContext context) {
    final AppLocalizations strings = context.l10n;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: burstGap),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.transparent,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: EvaStickerPalette.of(StickerSlot.sun)
                      .withValues(alpha: burstGlowAlpha),
                  blurRadius: burstGlowBlur,
                  spreadRadius: burstGlowBlur / 2,
                ),
              ],
            ),

            child: const SunBurst(size: burstSize),
          ),
        ),
        _Score(result: result, strings: strings),
        const SizedBox(height: messageGap),
        Text(
          strings.messageFor(
            isCorrect: result.isCorrect,
            readingCompleted: result.readingCompleted,
          ),
          textAlign: TextAlign.center,

          style: arabicAware(
            Theme.of(context).textTheme.bodyLarge!.copyWith(
              fontSize: 16,
              height: 1.55,
              color: context.colors.ink2,
            ),
            Directionality.of(context),
          ),
        ),
        const SizedBox(height: statGapBottom),
        _StreakPill(result: result, strings: strings),
        const SizedBox(height: statGapBottom),
        _StatRow(result: result, strings: strings),
        const SizedBox(height: statGapBottom),
        SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              EvaButton(
                label: strings.resultReflectAgain,
                labelFamily: _ctaFamily(context),
                onPressed: onReflectAgain,
              ),
              const SizedBox(height: buttonGap),
              EvaButton(
                label: strings.resultBackHome,
                labelFamily: _ctaFamily(context),
                variant: EvaButtonVariant.secondary,
                onPressed: onBackHome,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _ctaFamily(BuildContext context) =>
      arabicAwareFamily(Directionality.of(context), EvaTypography.uiFamily);
}

enum ResultSheetAction { reflectAgain, backHome }

class _Score extends StatelessWidget {
  const _Score({required this.result, required this.strings});

  final SubmitResult result;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(
        _StatRow._countIn(strings, result.currentTotalPoints),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.displayLarge!.copyWith(
          fontSize: ResultSheet.scoreFontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: ResultSheet.scoreLetterSpacing,
          height: 1,

          fontFamily: arabicAwareFamily(
            Directionality.of(context),
            EvaTypography.displayFamily,
          ),
          color: context.colors.ink,
        ),
      ),
      const SizedBox(height: EvaSpacing.xs),
      Text(
        strings.resultTotalCaption(result.currentTotalPoints),
        style: arabicAware(
          Theme.of(context).textTheme.bodySmall!,
          Directionality.of(context),
        ).copyWith(color: context.colors.ink2),
      ),
    ],
  );
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.result, required this.strings});

  final SubmitResult result;
  final AppLocalizations strings;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final Brightness brightness = Theme.of(context).brightness;

    return Container(
      padding: ResultSheet.pillPadding,
      decoration: BoxDecoration(
        color: colors.ember.withValues(
          alpha: brightness == Brightness.dark
              ? ResultSheet.darkPillAlpha
              : ResultSheet.lightPillAlpha,
        ),
        borderRadius: BorderRadius.circular(999),

        border: Border.all(
          color: colors.ember.withValues(alpha: ResultSheet.pillBorderAlpha),
        ),

        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.ember.withValues(alpha: ResultSheet.pillGlowAlpha),
            blurRadius: ResultSheet.pillGlowBlur,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            width: ResultSheet.pillFlameWidth,
            height: ResultSheet.pillFlameHeight,
            child: FittedBox(
              child: StreakFlame(semanticLabel: strings.resultDay),
            ),
          ),
          const SizedBox(width: ResultSheet.pillGap),
          Text(
            strings.streakLabelFor(
              current: result.currentStreak,
              longest: result.longestStreak,
            ),
            style: arabicAware(
              Theme.of(context).textTheme.bodyMedium!,
              Directionality.of(context),
            ).copyWith(fontWeight: FontWeight.w600, color: colors.ink),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  _StatRow({required this.result, required this.strings})
    : tiles = tilesFor(
        pointsEarned: result.pointsEarned,
        longestStreak: result.longestStreak,
        strings: strings,
      );

  final SubmitResult result;
  final AppLocalizations strings;

  final List<(String, String)> tiles;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      for (int index = 0; index < tiles.length; index++)
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == tiles.length - 1 ? 0 : ResultSheet.statGap,
            ),
            child: StatTile(value: tiles[index].$1, label: tiles[index].$2),
          ),
        ),
    ],
  );

  static List<(String, String)> tilesFor({
    required int pointsEarned,
    required int longestStreak,
    required AppLocalizations strings,
  }) => <(String, String)>[
    (_countIn(strings, pointsEarned), strings.resultThisAnswer),
    (_countIn(strings, longestStreak), strings.resultBestRun),
  ];

  static String _countIn(AppLocalizations strings, int value) =>
      strings.digits(value);
}
