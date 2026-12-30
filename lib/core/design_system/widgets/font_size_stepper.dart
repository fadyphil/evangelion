import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

const int kFontStepMin = 1;

const int kFontStepMax = 5;

int clampFontStep(int step) => step.clamp(kFontStepMin, kFontStepMax);

int fontStepFromScaler(TextScaler scaler) {
  final double scale = scaler.scale(1.0);
  int step = kFontStepMin;
  for (int candidate = kFontStepMin; candidate <= kFontStepMax; candidate++) {
    if (evaScalerFor(candidate).scale(1.0) == scale) return candidate;
    step = candidate;
  }
  return step;
}

@immutable
class FontSizeStepperLabels {
  const FontSizeStepperLabels({
    required this.decrease,
    required this.increase,
    required this.track,
  });

  final String decrease;

  final String increase;

  final String track;
}

class FontSizeStepper extends StatelessWidget {
  const FontSizeStepper({
    required this.step,
    required this.onChanged,
    required this.labels,
    super.key,
  });

  final FontSizeStepperLabels labels;

  final int step;

  final ValueChanged<int> onChanged;

  static const double trackWidth = 80;

  static const double trackHeight = 3;

  static const double thumbSize = 15;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final int current = clampFontStep(step);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _ScaleLetter(size: EvaSpacing.md, colors: colors),
        const SizedBox(width: EvaSpacing.sm),
        IconActionButton(
          icon: Icons.remove,
          tooltip: labels.decrease,

          tooltipFamily: arabicAwareFamily(
            Directionality.of(context),
            EvaTypography.uiFamily,
          ),
          onPressed: current > kFontStepMin
              ? () => onChanged(clampFontStep(current - 1))
              : null,
          size: EvaSpacing.xxxl,
        ),
        const SizedBox(width: EvaSpacing.xs),
        _Track(
          step: current,
          colors: colors,
          onChanged: onChanged,
          labels: labels,
        ),
        const SizedBox(width: EvaSpacing.xs),
        IconActionButton(
          icon: Icons.add,
          tooltip: labels.increase,

          tooltipFamily: arabicAwareFamily(
            Directionality.of(context),
            EvaTypography.uiFamily,
          ),
          onPressed: current < kFontStepMax
              ? () => onChanged(clampFontStep(current + 1))
              : null,
          size: EvaSpacing.xxxl,
        ),
        const SizedBox(width: EvaSpacing.sm),
        _ScaleLetter(size: EvaSpacing.lg + EvaSpacing.xs, colors: colors),
      ],
    );
  }
}

class _ScaleLetter extends StatelessWidget {
  const _ScaleLetter({required this.size, required this.colors});

  final double size;
  final EvaColors colors;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      'A',
      style: TextStyle(
        fontFamily: EvaTypography.uiFamily,
        fontSize: size,
        color: colors.ink2,
      ),
    ),
  );
}

class _Track extends StatelessWidget {
  const _Track({
    required this.step,
    required this.colors,
    required this.onChanged,
    required this.labels,
  });

  final FontSizeStepperLabels labels;

  final int step;
  final EvaColors colors;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const int span = kFontStepMax - kFontStepMin;
    final double fraction = span == 0 ? 0 : (step - kFontStepMin) / span;

    const double travel =
        FontSizeStepper.trackWidth - FontSizeStepper.thumbSize;

    return Semantics(
      slider: true,

      label: labels.track,
      value: '$step',
      increasedValue: '${clampFontStep(step + 1)}',
      decreasedValue: '${clampFontStep(step - 1)}',
      onIncrease: step < kFontStepMax
          ? () => onChanged(clampFontStep(step + 1))
          : null,
      onDecrease: step > kFontStepMin
          ? () => onChanged(clampFontStep(step - 1))
          : null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (DragUpdateDetails details) {
          final double dx =
              details.localPosition.dx - FontSizeStepper.thumbSize / 2;
          final double travelled = travel == 0 ? 0 : dx / travel;
          onChanged(
            clampFontStep(
              kFontStepMin + (travelled.clamp(0.0, 1.0) * span).round(),
            ),
          );
        },
        child: SizedBox(
          width: FontSizeStepper.trackWidth,
          height: FontSizeStepper.thumbSize,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: <Widget>[
              Container(
                height: FontSizeStepper.trackHeight,
                decoration: BoxDecoration(
                  color: colors.ink.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(EvaRadii.chip),
                ),
              ),
              Positioned(
                left: travel * fraction,
                child: Container(
                  width: FontSizeStepper.thumbSize,
                  height: FontSizeStepper.thumbSize,
                  decoration: BoxDecoration(
                    color: colors.ember,
                    shape: BoxShape.circle,

                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colors.ember.withValues(alpha: 0.7),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
