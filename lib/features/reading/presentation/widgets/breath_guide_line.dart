import 'package:evangelion/core/common/cycle_phase.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/reading/domain/breath_guide.dart';
import 'package:material_ui/material_ui.dart';

class BreathGuideLine extends StatefulWidget {
  const BreathGuideLine({super.key});

  static const double height = 2;

  static const double radius = 2;

  static const double bottomGap = 14;

  @override
  State<BreathGuideLine> createState() => _BreathGuideLineState();
}

class _BreathGuideLineState extends State<BreathGuideLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: kBreathCycle,
  );

  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _sync();
  }

  void _sync() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop(canceled: false);
      _running = false;
      return;
    }
    if (_running) return;
    _controller.repeat();
    _running = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final BreathPhase phase = _running
            ? breathPhaseAt(
                Curves.easeInOut.transform(
                  halfCycleProgress(_controller.value),
                ),
              )
            : kBreathRest;

        return Padding(
          padding: const EdgeInsets.only(bottom: BreathGuideLine.bottomGap),
          child: Transform.scale(
            scale: phase.scale,
            child: Opacity(
              opacity: phase.opacity,
              child: SizedBox(
                width: double.infinity,
                height: BreathGuideLine.height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(BreathGuideLine.radius),

                    gradient: LinearGradient(
                      colors: <Color>[
                        Colors.transparent,
                        colors.ember,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
