import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class EvaToggleLabels {
  const EvaToggleLabels({required this.on, required this.off});

  final String on;

  final String off;
}

class EvaToggle extends StatelessWidget {
  const EvaToggle({
    required this.value,
    required this.onChanged,
    required this.labels,
    super.key,
  });

  final bool value;

  final ValueChanged<bool> onChanged;

  final EvaToggleLabels labels;

  static const Size trackSize = Size(38, 20);

  static const Size tapTarget = Size(44, 24);

  static const double knobSize = 16;

  static const double knobInset = 2;

  static const double knobTravel = 20;

  static const Curve knobCurve = Cubic(0.34, 1.56, 0.64, 1);

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    final bool animate = !MediaQuery.disableAnimationsOf(context);

    return Semantics(
      toggled: value,
      label: value ? labels.on : labels.off,
      excludeSemantics: true,

      onTap: () => onChanged(!value),
      child: EvaFocusRing(
        radius: tapTarget.height / 2,
        child: EvaInk(
          onPressed: () => onChanged(!value),
          borderRadius: BorderRadius.circular(tapTarget.height / 2),
          child: SizedBox(
            width: tapTarget.width,
            height: tapTarget.height,
            child: Center(
              child: AnimatedContainer(
                duration: animate ? EvaMotion.screen : Duration.zero,
                curve: knobCurve,
                width: trackSize.width,
                height: trackSize.height,
                padding: const EdgeInsets.symmetric(horizontal: knobInset),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value
                      ? colors.ember.withValues(alpha: 0.3)
                      : colors.ink.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(trackSize.height / 2),

                  boxShadow: value
                      ? <BoxShadow>[
                          BoxShadow(
                            color: colors.ember.withValues(alpha: 0.8),
                            blurRadius: 10,
                          ),
                        ]
                      : const <BoxShadow>[],
                ),
                child: Container(
                  width: knobSize,
                  height: knobSize,
                  decoration: BoxDecoration(
                    color: EvaToggleKnob.color,
                    shape: BoxShape.circle,
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colors.ink.withValues(alpha: 0.25),
                        offset: const Offset(0, 1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class EvaToggleKnob {
  static const Color color = Color(0xFFFFFFFF);
}
