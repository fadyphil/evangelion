import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class StreakChip extends StatelessWidget {
  const StreakChip({
    required this.status,
    required this.days,
    required this.semanticLabel,
    required this.loadingLabel,
    required this.daysLabel,
    this.failureMessage,
    this.onRetry,
    super.key,
  });

  final HomeSectionStatus status;

  final String loadingLabel;

  final int? days;

  final String semanticLabel;

  final String daysLabel;

  final String? failureMessage;

  final VoidCallback? onRetry;

  static const double flameSize = 17;

  static const double gap = 9;

  static const EdgeInsets padding = EdgeInsets.fromLTRB(11, 7, 14, 7);

  static const double rimAlpha = 0.35;

  static const double fillAlpha = 0.06;

  static const double numberSize = 17;

  static const double unitSize = 8.5;

  static const double unitTracking = 0.14;

  static const double skeletonWidth = 89;

  static const double skeletonHeight = 33;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final int? count = days;
    final String? message = failureMessage;

    return switch (status) {
      HomeSectionStatus.loading => EvaSkeleton(
        label: loadingLabel,
        child: const EvaBoneBlock(
          width: skeletonWidth,
          height: skeletonHeight,
          radius: EvaRadii.chip,
        ),
      ),

      HomeSectionStatus.ready =>
        count == null ? const SizedBox.shrink() : _pill(context, colors, count),

      HomeSectionStatus.failed =>
        message == null
            ? const SizedBox.shrink()
            : IconActionButton(
                icon: Icons.sync_problem_outlined,
                tooltip: message,
                tooltipFamily: arabicAwareFamily(
                  Directionality.of(context),
                  EvaTypography.uiFamily,
                ),
                onPressed: onRetry,
              ),
    };
  }

  Widget _pill(BuildContext context, EvaColors colors, int count) {
    return Semantics(
      container: true,
      label: '$semanticLabel: $count $daysLabel',
      excludeSemantics: true,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: colors.ember.withValues(alpha: fillAlpha),
          borderRadius: const BorderRadius.all(Radius.circular(EvaRadii.chip)),
          border: Border.all(color: colors.ember.withValues(alpha: rimAlpha)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            StreakFlame(size: flameSize, semanticLabel: semanticLabel),
            const SizedBox(width: gap),

            Text(
              context.l10n.digits(count),
              style: arabicAware(
                EvaTypography.textTheme(colors).headlineSmall!.copyWith(
                  fontFamily: EvaTypography.scriptureFamily,
                  fontSize: numberSize,
                  fontWeight: FontWeight.w600,
                  color: colors.ember,
                  height: 1,
                ),
                Directionality.of(context),
              ),
            ),
            const SizedBox(width: gap),

            Text(
              monoCapsText(daysLabel, Directionality.of(context)),
              style:
                  arabicAware(
                    EvaTypography.monoCaps(colors).copyWith(
                      fontSize: unitSize,
                      letterSpacing: unitTracking,
                      color: colors.ink2,
                    ),
                    Directionality.of(context),
                  ).copyWith(
                    letterSpacing:
                        Directionality.of(context) == TextDirection.rtl
                        ? 0
                        : unitTracking,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
