import 'package:evangelion/core/design_system/barrel.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class JourneyRing {
  const JourneyRing({
    required this.label,
    required this.value,
    required this.fraction,
    required this.stroke,
  });

  final String label;
  final String value;
  final double fraction;
  final Color stroke;
}

class JourneyRingsRow extends StatefulWidget {
  const JourneyRingsRow({required this.rings, super.key});

  final List<JourneyRing> rings;

  static const double gap = 26;
  static const double gapAbove = 20;
  static const double gapBelow = 8;
  static const double ringSize = 64;
  static const double ringRadius = 26;
  static const double strokeWidth = 6;
  static const double dashArray = 163;
  static const double valuePull = 34;
  static const double labelGap = 16;
  static const double valueSize = 11;
  static const double labelSize = 8.5;
  static const double labelSizeArabic = 10;
  static const double labelTracking = 1.19;
  static const Duration entranceDelay = Duration(milliseconds: 200);
  static const Duration drawDuration = Duration(milliseconds: 1100);
  static const Duration entranceDuration = Duration(milliseconds: 200 + 1100);
  static const Curve drawCurve = Cubic(0.16, 1, 0.3, 1);

  @override
  State<JourneyRingsRow> createState() => _JourneyRingsRowState();
}

class _JourneyRingsRowState extends State<JourneyRingsRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _progress;

  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: JourneyRingsRow.entranceDuration,
    );
    _progress = _controller.drive(
      CurveTween(
        curve: const Interval(200 / 1300, 1, curve: JourneyRingsRow.drawCurve),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    if (!MediaQuery.disableAnimationsOf(context)) _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool animate = !MediaQuery.disableAnimationsOf(context);

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double progress = animate ? _progress.value : 1;

        return Padding(
          padding: const EdgeInsets.only(
            top: JourneyRingsRow.gapAbove,
            bottom: JourneyRingsRow.gapBelow,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              for (
                int index = 0;
                index < widget.rings.length;
                index++
              ) ...<Widget>[
                if (index > 0) const SizedBox(width: JourneyRingsRow.gap),
                _RingBox(ring: widget.rings[index], progress: progress),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _RingBox extends StatelessWidget {
  const _RingBox({required this.ring, required this.progress});

  final JourneyRing ring;

  final double progress;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: JourneyRingsRow.ringSize),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: 40),
              Text(
                ring.value,
                textAlign: TextAlign.center,
                style: arabicAware(
                  EvaTypography.monoCaps(colors).copyWith(
                    fontSize: JourneyRingsRow.valueSize,
                    letterSpacing: 0,
                    color: colors.ink,
                  ),
                  direction,
                ),
              ),
              const SizedBox(height: 30),
              Text(
                monoCapsText(ring.label, direction),
                textAlign: TextAlign.center,
                style: arabicAware(
                  EvaTypography.monoCaps(colors).copyWith(
                    fontSize: direction == TextDirection.rtl
                        ? JourneyRingsRow.labelSizeArabic
                        : JourneyRingsRow.labelSize,
                    letterSpacing: direction == TextDirection.rtl
                        ? 0
                        : JourneyRingsRow.labelTracking,
                    color: colors.ink2,
                  ),
                  direction,
                ),
              ),
            ],
          ),

          SizedBox.square(
            dimension: JourneyRingsRow.ringSize,
            child: _JourneyRingChart(
              fraction: ring.fraction * progress,
              stroke: ring.stroke,
              track: colors.glassBorder,
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyRingChart extends StatelessWidget {
  const _JourneyRingChart({
    required this.fraction,
    required this.stroke,
    required this.track,
  });

  final double fraction;
  final Color stroke;
  final Color track;

  static const double _centerSpace =
      JourneyRingsRow.ringRadius - JourneyRingsRow.strokeWidth / 2;

  @override
  Widget build(BuildContext context) {
    final double value = fraction.clamp(0.0, 1.0);

    final PieChartData trackData = PieChartData(
      startDegreeOffset: -90,
      sectionsSpace: 0,
      centerSpaceRadius: _centerSpace,
      centerSpaceColor: Colors.transparent,
      pieTouchData: PieTouchData(enabled: false),
      sections: <PieChartSectionData>[
        PieChartSectionData(
          value: 1,
          color: track,
          radius: JourneyRingsRow.strokeWidth,
          showTitle: false,
        ),
      ],
    );

    final PieChartData arcData = PieChartData(
      startDegreeOffset: -90,
      sectionsSpace: 0,
      centerSpaceRadius: _centerSpace,
      centerSpaceColor: Colors.transparent,
      pieTouchData: PieTouchData(enabled: false),
      sections: <PieChartSectionData>[
        PieChartSectionData(
          value: value,
          color: stroke,
          radius: JourneyRingsRow.strokeWidth,
          showTitle: false,

          cornerRadius: value >= 1 ? 0 : JourneyRingsRow.strokeWidth / 2,
        ),
        if (value < 1)
          PieChartSectionData(
            value: 1 - value,
            color: Colors.transparent,
            radius: JourneyRingsRow.strokeWidth,
            showTitle: false,
          ),
      ],
    );

    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        PieChart(trackData, duration: Duration.zero),
        PieChart(arcData, duration: Duration.zero),
      ],
    );
  }
}

// class JourneyRingPainter extends CustomPainter {
//   const JourneyRingPainter({
//     required this.fraction,
//     required this.stroke,
//     required this.track,
//   });

//   final double fraction;

//   final Color stroke;

//   final Color track;

//   double get startAngle => -math.pi / 2;

//   double get sweepAngle => 2 * math.pi * fraction;

//   double get dashOffset => JourneyRingsRow.dashArray * (1 - fraction);

//   @override
//   void paint(Canvas canvas, Size size) {
//     final Offset center = size.center(Offset.zero);
//     final Paint trackPaint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = JourneyRingsRow.strokeWidth
//       ..strokeCap = StrokeCap.round
//       ..color = track;
//     canvas.drawCircle(center, JourneyRingsRow.ringRadius, trackPaint);

//     if (sweepAngle <= 0) return;
//     final Paint arcPaint = Paint()
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = JourneyRingsRow.strokeWidth
//       ..strokeCap = StrokeCap.round
//       ..color = stroke;
//     canvas.drawArc(
//       Rect.fromCircle(center: center, radius: JourneyRingsRow.ringRadius),
//       startAngle,
//       sweepAngle,
//       false,
//       arcPaint,
//     );
//   }

//   @override
//   bool shouldRepaint(JourneyRingPainter oldDelegate) =>
//       oldDelegate.fraction != fraction ||
//       oldDelegate.stroke != stroke ||
//       oldDelegate.track != track;
// }
