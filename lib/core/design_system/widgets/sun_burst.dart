import 'dart:math' as math;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class SunBurstRay {
  const SunBurstRay({
    required this.index,
    required this.inner,
    required this.outer,
    required this.width,
  });

  final int index;

  final double inner;

  final double outer;

  final double width;

  Offset get start => _point(inner);

  Offset get end => _point(outer);

  Offset _point(double radius) =>
      Offset(50 + radius * math.cos(_angle), 50 + radius * math.sin(_angle));

  double get _angle => index * (2 * math.pi / sunBurstRayCount);
}

const int sunBurstRayCount = 14;

List<SunBurstRay> sunBurstRays() => <SunBurstRay>[
  for (int i = 0; i < sunBurstRayCount; i++)
    SunBurstRay(
      index: i,
      inner: sunBurstInnerRadius,
      outer: i.isEven ? sunBurstOuterRadiusEven : sunBurstOuterRadiusOdd,
      width: i.isEven ? sunBurstWidthEven : sunBurstWidthOdd,
    ),
];

const double sunBurstInnerRadius = 26;

const double sunBurstOuterRadiusEven = 46;

const double sunBurstOuterRadiusOdd = 39;

const double sunBurstWidthEven = 2.5;

const double sunBurstWidthOdd = 1.5;

@immutable
class SunBurstFleck {
  const SunBurstFleck({
    required this.centre,
    required this.radius,
    required this.alpha,
  });

  final Offset centre;

  final double radius;

  final double alpha;
}

const List<SunBurstFleck> sunBurstFlecks = <SunBurstFleck>[
  SunBurstFleck(centre: Offset(28, 18), radius: 2.5, alpha: 0.9),
  SunBurstFleck(centre: Offset(72, 16), radius: 2, alpha: 0.7),
  SunBurstFleck(centre: Offset(80, 60), radius: 2, alpha: 0.8),
  SunBurstFleck(centre: Offset(16, 64), radius: 2.5, alpha: 0.6),
  SunBurstFleck(centre: Offset(64, 82), radius: 2, alpha: 0.7),
];

const List<List<double>> sunBurstDiscs = <List<double>>[
  <double>[30, 0.12],
  <double>[24, 0.9],
  <double>[18, 0.6],
];

class SunBurst extends StatelessWidget {
  const SunBurst({this.size = 96, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _SunBurstPainter(colors)),
      ),
    );
  }
}

class _SunBurstPainter extends CustomPainter {
  const _SunBurstPainter(this.colors);

  final EvaColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final Color sun = EvaStickerPalette.of(StickerSlot.sun);

    for (final List<double> disc in sunBurstDiscs) {
      canvas.drawCircle(
        const Offset(50, 50),
        disc[0],
        Paint()..color = sun.withValues(alpha: disc[1]),
      );
    }

    final Paint rayPaint = Paint()
      ..color = sun
      ..strokeCap = StrokeCap.round;
    for (final SunBurstRay ray in sunBurstRays()) {
      canvas.drawLine(ray.start, ray.end, rayPaint..strokeWidth = ray.width);
    }

    final Paint fleckPaint = Paint()..color = colors.ember;
    for (final SunBurstFleck fleck in sunBurstFlecks) {
      canvas.drawCircle(
        fleck.centre,
        fleck.radius,
        fleckPaint..color = colors.ember.withValues(alpha: fleck.alpha),
      );
    }
  }

  @override
  bool shouldRepaint(_SunBurstPainter oldDelegate) =>
      oldDelegate.colors != colors;
}
