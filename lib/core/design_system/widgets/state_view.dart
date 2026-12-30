import 'dart:math' as math;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

enum StateViewTone { quiet, failure }

class StateView extends StatelessWidget {
  const StateView({
    required this.tone,
    required this.icon,
    required this.message,
    this.title,
    this.action,
    this.compact = false,
    super.key,
  });

  final StateViewTone tone;
  final IconData icon;
  final String message;
  final String? title;
  final Widget? action;
  final bool compact;

  static const double emblemSize = 136;

  static const double compactEmblemSize = 64;

  static const double iconSize = emblemSize * _Emblem.iconRatio;

  static const double compactGap = EvaSpacing.lg;

  static const double messageMaxWidth = 420;

  static TextStyle titleStyle(BuildContext context) => arabicAware(
    Theme.of(context).textTheme.headlineMedium!
        .copyWith(color: context.colors.ink),
    Directionality.of(context),
  );

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final _StateToneInk ink = _StateToneInk.of(tone, colors);
    final String? headline = title;
    final Widget? control = action;
    final bool broken = tone == StateViewTone.failure;

    if (compact) {
      return Row(
        children: <Widget>[
          _Settle(
            settleRotation: _settleRotation,
            settleScale: _settleScale,
            context: context,
            emblem: _Emblem(
              icon: icon,
              ink: ink,
              size: compactEmblemSize,
              broken: broken,
            ),
          ),
          const SizedBox(width: compactGap),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (headline != null) ...<Widget>[
                  Text(
                    headline,
                    textAlign: TextAlign.start,
                    style: _compactTitleStyle(context),
                  ),
                  const SizedBox(height: EvaSpacing.xs),
                ],
                Text(
                  message,
                  textAlign: TextAlign.start,
                  style: _messageStyle(context, ink, compact: true),
                ),
                if (control != null) ...<Widget>[
                  const SizedBox(height: EvaSpacing.md),
                  control,
                ],
              ],
            ),
          ),
        ],
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(EvaSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Settle(
              settleRotation: _settleRotation,
              settleScale: _settleScale,
              context: context,
              emblem: _Emblem(
                icon: icon,
                ink: ink,
                size: emblemSize,
                broken: broken,
              ),
            ),
            const SizedBox(height: EvaSpacing.xxl),
            _StateRule(stroke: ink.stroke, accent: ink.accent),
            const SizedBox(height: EvaSpacing.xl),
            if (headline != null) ...<Widget>[
              Text(
                headline,
                textAlign: TextAlign.center,
                style: titleStyle(context),
              ),
              const SizedBox(height: EvaSpacing.sm),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: messageMaxWidth),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: _messageStyle(context, ink, compact: false),
              ),
            ),
            if (control != null) ...<Widget>[
              const SizedBox(height: EvaSpacing.xl),
              control,
            ],
          ],
        ),
      ),
    );
  }

  TextStyle _compactTitleStyle(BuildContext context) => arabicAware(
    Theme.of(context).textTheme.titleMedium!
        .copyWith(color: context.colors.ink),
    Directionality.of(context),
  );

  TextStyle _messageStyle(
    BuildContext context,
    _StateToneInk ink, {
    required bool compact,
  }) {
    final TextTheme type = Theme.of(context).textTheme;
    final TextStyle base = switch ((tone, compact)) {
      (StateViewTone.quiet, true) => type.bodyMedium!.copyWith(
        color: ink.message,
      ),
      (StateViewTone.quiet, false) => type.bodyLarge!.copyWith(
        color: ink.message,
      ),
      (StateViewTone.failure, true) => type.bodyMedium!.copyWith(
        color: ink.message,
      ),
      (StateViewTone.failure, false) => type.titleMedium!.copyWith(
        color: ink.message,
      ),
    };
    return arabicAware(base, Directionality.of(context));
  }

  static const double _settleRotation = 0.08;

  static const double _settleScale = 0.92;
}

class _Settle extends StatelessWidget {
  const new({
    required this._settleRotation,
    required this._settleScale,
    required this.context,
    required this.emblem,
  });

  final double _settleRotation;
  final double _settleScale;
  final BuildContext context;
  final Widget emblem;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return emblem;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: EvaMotion.screen,
      curve: EvaMotion.interactiveCurve,
      builder: (BuildContext context, double value, Widget? child) {
        return Transform.rotate(
          angle: (1 - value) * -_settleRotation,
          child: Transform.scale(
            scale: _settleScale + (1 - _settleScale) * value,
            child: child,
          ),
        );
      },
      child: emblem,
    );
  }
}

@immutable
class _StateToneInk {
  const _StateToneInk({
    required this.icon,
    required this.message,
    required this.stroke,
    required this.wash,
    required this.accent,
    required this.disc,
  });

  factory _StateToneInk.of(StateViewTone tone, EvaColors colors) {
    return switch (tone) {
      StateViewTone.quiet => _StateToneInk(
        icon: colors.ink2,
        message: colors.ink2,
        stroke: colors.ink3,
        wash: colors.ember,
        accent: colors.emberInk,

        disc: colors.raised,
      ),
      StateViewTone.failure => _StateToneInk(
        icon: colors.err,
        message: colors.ink,
        stroke: colors.err,
        wash: colors.err,
        accent: colors.errInk,
        disc: colors.err.withValues(alpha: 0.10),
      ),
    };
  }

  final Color icon;

  final Color message;

  final Color stroke;

  final Color wash;

  final Color accent;

  final Color disc;
}

class _Emblem extends StatelessWidget {
  const _Emblem({
    required this.icon,
    required this.ink,
    required this.size,
    required this.broken,
  });

  final IconData icon;
  final _StateToneInk ink;
  final double size;
  final bool broken;

  static const double iconRatio = 0.32;

  static const double orbitRatio = 0.455;

  static const List<(double, double)> satellites = <(double, double)>[
    (-0.44 * math.pi, 0.085),
    (0.16 * math.pi, 0.052),
    (0.84 * math.pi, 0.038),
  ];

  @override
  Widget build(BuildContext context) {
    final double orbitRadius = size * orbitRatio;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CustomPaint(
            size: Size.square(size),
            painter: _OrbitPainter(
              stroke: ink.stroke,
              wash: ink.wash,
              accent: ink.accent,
              disc: ink.disc,
              broken: broken,
            ),
          ),
          if (!broken)
            for (final (double angle, double ratio) in satellites)
              Transform.translate(
                offset: Offset(math.cos(angle), math.sin(angle)) * orbitRadius,
                child: FourPointedStar(size: size * ratio, color: ink.accent),
              ),
          Icon(icon, size: size * iconRatio, color: ink.icon),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.stroke,
    required this.wash,
    required this.accent,
    required this.disc,
    required this.broken,
  });

  final Color stroke;

  final Color wash;

  final Color accent;

  final Color disc;

  final bool broken;

  static const double _discRatio = 0.28;

  static const double _orbitRatio = 0.455;

  static const int _orbitSegments = 30;

  static const double _dashFraction = 0.42;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double unit = size.shortestSide;
    final double strokeWidth = math.max(1, unit * 0.008);
    final double orbitRadius = unit * _orbitRatio;

    _paintWash(canvas, center, unit);
    _paintDisc(canvas, center, unit, strokeWidth);

    final Paint orbit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = stroke.withValues(alpha: 0.8);
    final Rect rect = Rect.fromCircle(center: center, radius: orbitRadius);

    if (broken) {
      _paintBroken(canvas, center, rect, orbitRadius, strokeWidth, orbit);
    } else {
      _paintQuiet(canvas, rect, orbit);
    }
  }

  void _paintWash(Canvas canvas, Offset center, double unit) {
    final double radius = unit * 0.5;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.16, -0.24),
          radius: 0.62,
          colors: <Color>[
            wash.withValues(alpha: 0.18),
            wash.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _paintDisc(
    Canvas canvas,
    Offset center,
    double unit,
    double strokeWidth,
  ) {
    final double radius = unit * _discRatio;
    canvas.drawCircle(center, radius, Paint()..color = disc);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = stroke.withValues(alpha: 0.42),
    );
  }

  void _paintQuiet(Canvas canvas, Rect rect, Paint orbit) {
    const double step = (math.pi * 2) / _orbitSegments;
    for (int index = 0; index < _orbitSegments; index++) {
      canvas.drawArc(rect, index * step, step * _dashFraction, false, orbit);
    }
  }

  void _paintBroken(
    Canvas canvas,
    Offset center,
    Rect rect,
    double orbitRadius,
    double strokeWidth,
    Paint orbit,
  ) {
    canvas.drawArc(rect, math.pi * 0.86, math.pi * 1.78, false, orbit);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: orbitRadius * 1.05),
      math.pi * -0.55,
      math.pi * 0.82,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = stroke.withValues(alpha: 0.55),
    );

    const double gap = math.pi * 0.75;
    final List<(double, double)> points = <(double, double)>[
      (gap + 0.10, 0.62),
      (gap - 0.08, 0.78),
      (gap + 0.06, 0.94),
      (gap - 0.02, 1.12),
    ];
    final Path crack = Path();
    for (int index = 0; index < points.length; index++) {
      final (double angle, double ratio) = points[index];
      final Offset point =
          center +
          Offset(math.cos(angle), math.sin(angle)) * (orbitRadius * ratio);
      if (index == 0) {
        crack.moveTo(point.dx, point.dy);
      } else {
        crack.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      crack,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth * 1.25
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = accent.withValues(alpha: 0.9),
    );

    for (final double angle in <double>[math.pi * 0.60, math.pi * 0.90]) {
      final Offset direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (orbitRadius * 1.14),
        center + direction * (orbitRadius * 1.23),
        Paint()
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..color = stroke.withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) =>
      oldDelegate.broken != broken ||
      oldDelegate.stroke != stroke ||
      oldDelegate.wash != wash ||
      oldDelegate.accent != accent ||
      oldDelegate.disc != disc;
}

class _StateRule extends StatelessWidget {
  const _StateRule({required this.stroke, required this.accent});

  final Color stroke;

  final Color accent;

  static const double width = 200;

  static const double height = 9;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: width),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    stroke.withValues(alpha: 0),
                    stroke.withValues(alpha: 0.55),
                    stroke.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            Transform.rotate(
              angle: math.pi / 4,
              child: SizedBox.square(
                dimension: 4,
                child: DecoratedBox(decoration: BoxDecoration(color: accent)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
