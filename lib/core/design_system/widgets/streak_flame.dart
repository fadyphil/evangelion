import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class StreakFlame extends StatelessWidget {
  const StreakFlame({this.size = 18, this.semanticLabel = 'Streak', super.key});

  final double size;

  final String semanticLabel;

  static const double aspect = 16 / 20;

  double get width => size * aspect;

  static const double flameGlowBlur = 14;

  static const double flameGlowSigma = flameGlowBlur / 2;

  static const double flameGlowAlpha = 0.85;

  static const double flameSolidAlpha = 0.25;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: SizedBox(
        width: width,
        height: size,
        child: CustomPaint(painter: _FlamePainter(colors.ember)),
      ),
    );
  }
}

final Path flamePath = Path()
  ..moveTo(8, 0)
  ..cubicTo(8, 0, 4, 5, 4, 9)
  ..cubicTo(4, 10.5, 4.5, 12, 6, 13)
  ..cubicTo(5.5, 11, 6.5, 9, 8, 8)
  ..cubicTo(9, 10, 9.5, 11, 9, 13)
  ..cubicTo(10.5, 12, 11, 10.5, 11, 9)
  ..cubicTo(11, 7, 10, 5, 10, 5)
  ..cubicTo(11.5, 6.5, 12, 9, 12, 11)
  ..cubicTo(12, 14.5, 10.5, 17, 8, 19)
  ..cubicTo(5.5, 17, 4, 14.5, 4, 11)
  ..cubicTo(4, 10.5, 4.05, 10, 4.1, 9.5)
  ..cubicTo(2.5, 11, 2, 13, 2, 15)
  ..cubicTo(2, 17.8, 4.7, 20, 8, 20)
  ..cubicTo(11.3, 20, 14, 17.8, 14, 15)
  ..cubicTo(14, 10, 8, 0, 8, 0)
  ..close();

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 16, size.height / 20);

    canvas.drawPath(
      flamePath,
      Paint()
        ..color = color.withValues(alpha: StreakFlame.flameGlowAlpha)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          StreakFlame.flameGlowSigma,
        ),
    );

    canvas.drawPath(flamePath, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FlamePainter oldDelegate) => oldDelegate.color != color;
}
