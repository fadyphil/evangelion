import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

class GoldFlecks extends StatelessWidget {
  const GoldFlecks({required this.offsets, this.dense = false, super.key});

  final List<Offset> offsets;

  final bool dense;

  static const int flecksPerFloatCycle = 10;

  @override
  Widget build(BuildContext context) {
    final EvaNeuralMotion motion = NeuralMotionScope.of(context);

    final bool animate =
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.infinite,
          painter: _GoldFleckPainter(
            offsets: offsets,
            dense: dense,

            motion: motion,
            animate: animate,
            color: context.colors.ember,
          ),
        ),
      ),
    );
  }
}

const double kFleckRadius = 2.5;

const double kFleckGlow = 10;

const double kFleckTravel = 9;

const double kFleckOpacityHigh = 0.85;
const double kFleckOpacityLow = 0.35;

const double kFleckDenseScale = 2.2;
const double kFleckDenseAlpha = 0.28;

const double kFleckPhaseSpread = 0.2;

double goldFleckTriangle(double phase) =>
    1 - (2 * (phase % 1.0) - 1).abs().clamp(0.0, 1.0);

double goldFleckPhase({
  required double clock,
  required int index,
  required int count,
}) {
  if (count <= 0) return 0.0;
  final double fleckPhase = clock * GoldFlecks.flecksPerFloatCycle;
  return (fleckPhase + (index / count) * kFleckPhaseSpread) % 1.0;
}

class _GoldFleckPainter extends CustomPainter {
  _GoldFleckPainter({
    required this.offsets,
    required this.dense,
    required this.motion,
    required this.animate,
    required this.color,
  }) : super(repaint: motion.repaint);

  final List<Offset> offsets;
  final bool dense;

  final EvaNeuralMotion motion;

  final bool animate;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double clock = animate ? motion.floatValue : 0.0;
    for (int i = 0; i < offsets.length; i++) {
      final double triangle = goldFleckTriangle(
        goldFleckPhase(clock: clock, index: i, count: offsets.length),
      );
      final Offset centre = offsets[i] + Offset(0, -kFleckTravel * triangle);
      final double alpha =
          kFleckOpacityHigh + (kFleckOpacityLow - kFleckOpacityHigh) * triangle;

      canvas.drawCircle(
        centre,
        kFleckRadius,
        Paint()
          ..shader =
              RadialGradient(
                colors: <Color>[
                  color.withValues(alpha: alpha),
                  color.withValues(alpha: 0),
                ],
              ).createShader(
                Rect.fromCircle(center: centre, radius: kFleckGlow / 2),
              ),
      );

      canvas.drawCircle(
        centre,
        kFleckRadius,
        Paint()..color = color.withValues(alpha: alpha),
      );
      if (dense) {
        canvas.drawCircle(
          centre,
          kFleckRadius * kFleckDenseScale,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = color.withValues(alpha: kFleckDenseAlpha * alpha),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GoldFleckPainter oldDelegate) =>
      oldDelegate.animate != animate ||
      oldDelegate.dense != dense ||
      oldDelegate.color != color ||
      !listEquals(oldDelegate.offsets, offsets);
}
