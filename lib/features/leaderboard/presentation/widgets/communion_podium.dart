import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

const int _kPodiumGrowthMs = 600;
const int _kPodiumFirstDelayMs = 120;
const int _kPodiumDelayStepMs = 80;
const int _kPodiumLastDelayMs = _kPodiumFirstDelayMs + 2 * _kPodiumDelayStepMs;
const int _kPodiumEntranceMs = _kPodiumLastDelayMs + _kPodiumGrowthMs;

class CommunionPodium extends StatefulWidget {
  const CommunionPodium({
    required this.topRows,
    required this.metric,
    required this.isVeiled,
    this.readerStandingRank,
    super.key,
  });

  final List<LeaderboardRow> topRows;
  final LeaderboardMetric metric;
  final bool isVeiled;
  final int? readerStandingRank;

  @override
  State<CommunionPodium> createState() => _CommunionPodiumState();
}

class _CommunionPodiumState extends State<CommunionPodium>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<Animation<double>> _growths;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _growths = <Animation<double>>[
      for (int column = 0; column < 3; column++) _growthFor(column),
    ];
    _controller.forward();
  }

  Animation<double> _growthFor(int column) {
    final int delayMs = _kPodiumFirstDelayMs + column * _kPodiumDelayStepMs;
    return _controller.drive(
      CurveTween(
        curve: Interval(
          delayMs / _kPodiumEntranceMs,
          (delayMs + _kPodiumGrowthMs) / _kPodiumEntranceMs,
          curve: EvaMotion.achievementCurve,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.topRows.isEmpty) {
      return const SizedBox.shrink();
    }

    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final LeaderboardRow? p2 = widget.topRows.length > 1
        ? widget.topRows[1]
        : null;
    final LeaderboardRow? p1 = widget.topRows.isNotEmpty
        ? widget.topRows[0]
        : null;
    final LeaderboardRow? p3 = widget.topRows.length > 2
        ? widget.topRows[2]
        : null;

    return Container(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: p2 != null
                ? _PodiumColumn(
                    row: p2,
                    place: 2,
                    barHeight: 84,
                    orbSize: 40,
                    growth: _growths[0],
                    isFirst: false,
                    metric: widget.metric,
                    isVeiled: widget.isVeiled,
                    isReader: widget.readerStandingRank == p2.rank,
                    controller: _controller,
                    reduceMotion: reduceMotion,
                  )
                : const SizedBox(height: 84),
          ),
          const SizedBox(width: 8),

          Expanded(
            child: p1 != null
                ? _PodiumColumn(
                    row: p1,
                    place: 1,
                    barHeight: 112,
                    orbSize: 46,
                    growth: _growths[1],
                    isFirst: true,
                    metric: widget.metric,
                    isVeiled: widget.isVeiled,
                    isReader: widget.readerStandingRank == p1.rank,
                    controller: _controller,
                    reduceMotion: reduceMotion,
                  )
                : const SizedBox(height: 112),
          ),
          const SizedBox(width: 8),

          Expanded(
            child: p3 != null
                ? _PodiumColumn(
                    row: p3,
                    place: 3,
                    barHeight: 64,
                    orbSize: 36,
                    growth: _growths[2],
                    isFirst: false,
                    metric: widget.metric,
                    isVeiled: widget.isVeiled,
                    isReader: widget.readerStandingRank == p3.rank,
                    controller: _controller,
                    reduceMotion: reduceMotion,
                  )
                : const SizedBox(height: 64),
          ),
        ],
      ),
    );
  }
}

class _PodiumColumn extends StatelessWidget {
  const _PodiumColumn({
    required this.row,
    required this.place,
    required this.barHeight,
    required this.orbSize,
    required this.growth,
    required this.isFirst,
    required this.metric,
    required this.isVeiled,
    required this.isReader,
    required this.controller,
    required this.reduceMotion,
  });

  final LeaderboardRow row;
  final int place;
  final double barHeight;
  final double orbSize;

  final Animation<double> growth;

  final bool isFirst;
  final LeaderboardMetric metric;
  final bool isVeiled;
  final bool isReader;
  final AnimationController controller;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    final String displayName = isVeiled && !isReader
        ? strings.leaderboardWitness(strings.digits(place))
        : (isReader
              ? '${row.fullName} · ${strings.leaderboardYou}'
              : row.fullName);

    final String valueText = switch (metric) {
      LeaderboardMetric.light => strings.digits(row.score),
      LeaderboardMetric.streaks => strings.digits(row.currentStreak),
    };

    final double monogramSize = 0.42 * orbSize;

    final Widget bar = _Bar(
      isFirst: isFirst,
      barHeight: barHeight,
      colors: colors,
      direction: direction,
      valueText: valueText,
    );

    final Widget animatedBar = reduceMotion
        ? bar
        : AnimatedBuilder(
            animation: controller,
            builder: (BuildContext context, Widget? child) {
              return Transform.scale(
                scaleY: growth.value,
                alignment: Alignment.bottomCenter,
                child: child,
              );
            },
            child: bar,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: orbSize,
          height: orbSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFirst
                ? colors.ember.withValues(alpha: 0.25)
                : colors.surface,
            border: Border.all(
              color: isFirst ? colors.emberInk : colors.glassBorder,
              width: isFirst ? 1.5 : 1.0,
            ),
            boxShadow: isFirst
                ? <BoxShadow>[
                    BoxShadow(
                      color: colors.ember.withValues(alpha: 0.55),
                      blurRadius: 22,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: isVeiled && !isReader
              ? FourPointedStar(
                  size: monogramSize,
                  color: colors.ink2,
                  outline: true,
                )
              : Text(
                  row.initials,
                  style: TextStyle(
                    fontSize: monogramSize,
                    fontWeight: FontWeight.w700,
                    color: isFirst ? colors.emberInk : colors.ink,
                  ),
                ),
        ),
        const SizedBox(height: 6),

        Text(
          displayName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: arabicAware(
            Theme.of(context).textTheme.bodySmall!.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isFirst ? colors.emberInk : colors.ink,
            ),
            direction,
          ),
        ),

        Text(
          strings.digits(place),
          style: arabicAware(
            EvaTypography.monoCaps(colors)
                .copyWith(fontSize: 9, color: colors.ink2, letterSpacing: 1.4),
            direction,
          ),
        ),
        const SizedBox(height: 6),

        animatedBar,
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const new({
    required this.isFirst,
    required this.barHeight,
    required this.colors,
    required this.direction,
    required this.valueText,
  });

  final bool isFirst;
  final double barHeight;
  final EvaColors colors;
  final TextDirection direction;
  final String valueText;

  @override
  Widget build(BuildContext context) {
    const BorderRadius barRadius = BorderRadius.only(
      topLeft: Radius.circular(16),
      topRight: Radius.circular(16),
      bottomLeft: Radius.circular(6),
      bottomRight: Radius.circular(6),
    );

    final Color rim = isFirst
        ? colors.emberInk.withValues(alpha: 0.5)
        : colors.glassBorder;

    return Container(
      height: barHeight,
      width: double.infinity,

      decoration: const BoxDecoration(borderRadius: barRadius),
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ClipRRect(
              borderRadius: barRadius,
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return BarChart(
                    BarChartData(
                      minY: 0,
                      maxY: barHeight,
                      alignment: BarChartAlignment.center,
                      barGroups: <BarChartGroupData>[
                        BarChartGroupData(
                          x: 0,
                          barRods: <BarChartRodData>[
                            BarChartRodData(
                              toY: barHeight,
                              width: constraints.maxWidth,
                              // The surface is transparent — the design's
                              // glass is the scaffold behind it — so the rod
                              // is the rim and nothing else.
                              color: Colors.transparent,
                              borderRadius: barRadius,
                              // **2, not 1.** fl_chart strokes the rod's path
                              // centred on its edge and this `ClipRRect` clips
                              // the outer half, so 1px would render as a
                              // half-pixel rim. 2px leaves the 1px the design
                              // asks for inside the bar.
                              borderSide: BorderSide(color: rim, width: 2),
                            ),
                          ],
                        ),
                      ],
                      titlesData: const FlTitlesData(show: false),
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      barTouchData: const BarTouchData(enabled: false),
                    ),
                    duration: Duration.zero,
                  );
                },
              ),
            ),
          ),
          Positioned.fill(
            child: ClipRRect(
              borderRadius: barRadius,
              child: GlassSurface(
                radius: 16,

                border: false,

                seam: false,

                padding: const EdgeInsets.only(top: 10),

                bloomColor: colors.bloom,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Text(
                    valueText,
                    style: arabicAware(
                      EvaTypography.monoCaps(colors).copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,

                        color: colors.emberInk,
                      ),
                      direction,
                    ),
                  ),
                ),
              ),
            ),
          ),

          if (isFirst)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 1.5,
              child: FractionallySizedBox(
                widthFactor: 0.7,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: LinearGradient(
                      colors: <Color>[
                        Colors.transparent,
                        colors.emberInk.withValues(alpha: 0.7),
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: colors.emberInk.withValues(alpha: 0.5),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: barRadius,
                border: Border.all(color: rim),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
