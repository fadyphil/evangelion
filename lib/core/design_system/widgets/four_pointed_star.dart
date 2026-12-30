import 'package:material_ui/material_ui.dart';

class FourPointedStar extends StatelessWidget {
  const FourPointedStar({
    required this.size,
    required this.color,
    this.outline = false,
    super.key,
  });

  final double size;

  final Color color;

  final bool outline;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _StarPainter(color: color, outline: outline),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.color, this.outline = false});

  final Color color;

  final bool outline;

  static const double waist = 0.25;

  static const double outlineStroke = 0.1;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Path path = Path()
      ..moveTo(w / 2, 0)
      ..conicTo(w * (0.5 + waist), h * (0.5 - waist), w, h / 2, 1)
      ..conicTo(w * (0.5 + waist), h * (0.5 + waist), w / 2, h, 1)
      ..conicTo(w * (0.5 - waist), h * (0.5 + waist), 0, h / 2, 1)
      ..conicTo(w * (0.5 - waist), h * (0.5 - waist), w / 2, 0, 1)
      ..close();

    final Paint paint = Paint()..color = color;
    if (outline) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.shortestSide * outlineStroke
        ..strokeJoin = StrokeJoin.round;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_StarPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.outline != outline;
}
