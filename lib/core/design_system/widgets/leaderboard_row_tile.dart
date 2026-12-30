import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/design_system/leaderboard_l10n.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class LeaderboardRowTile extends StatefulWidget {
  const LeaderboardRowTile({
    required this.row,
    required this.isReader,
    this.displayPosition,
    this.metric = LeaderboardMetric.light,
    this.isVeiled = false,
    this.isCheered = false,
    this.entranceIndex,
    this.onCheer,
    super.key,
  });

  final LeaderboardRow row;

  final bool isReader;

  final int? displayPosition;

  final LeaderboardMetric metric;

  final bool isVeiled;

  final bool isCheered;

  final int? entranceIndex;

  final VoidCallback? onCheer;

  static const double rankWidth = 24;

  static const double markSize = 30;

  @override
  State<LeaderboardRowTile> createState() => _LeaderboardRowTileState();
}

class _LeaderboardRowTileState extends State<LeaderboardRowTile>
    with SingleTickerProviderStateMixin {
  static const int entranceDurationMs = 300;

  static const int entranceBaseDelayMs = 80;

  static const int entranceStaggerMs = 45;

  static const double entranceRisePx = 10;

  AnimationController? _entrance;

  bool _started = false;

  static int _delayMsFor(int index) =>
      entranceBaseDelayMs + index * entranceStaggerMs;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_started) return;
    _started = true;
    final int? index = widget.entranceIndex;
    if (index == null) return;
    if (MediaQuery.disableAnimationsOf(context)) return;
    final AnimationController controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: _delayMsFor(index) + entranceDurationMs),
    );
    _entrance = controller;
    controller.forward();
  }

  @override
  void dispose() {
    _entrance?.dispose();
    super.dispose();
  }

  double _entranceProgress(AnimationController controller, int delayMs) {
    final int total = delayMs + entranceDurationMs;
    final double elapsed = controller.value * total;
    final double raw = (elapsed - delayMs) / entranceDurationMs;
    if (raw <= 0) return 0;
    if (raw >= 1) return 1;
    return EvaMotion.interactiveCurve.transform(raw);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    final TextTheme text = Theme.of(context).textTheme;
    final TextDirection direction = Directionality.of(context);
    final int position = widget.displayPosition ?? widget.row.rank;

    final String positionText = strings.digits(position);

    final String displayName = widget.isVeiled && !widget.isReader
        ? strings.leaderboardWitness(positionText)
        : (widget.isReader
              ? '${widget.row.fullName} · ${strings.leaderboardYou}'
              : widget.row.fullName);

    final String sublineText = switch (widget.metric) {
      LeaderboardMetric.light =>
        '${strings.digits(widget.row.currentStreak)} ${strings.leaderboardMetricStreaks}',
      LeaderboardMetric.streaks =>
        '${strings.digits(widget.row.score)} ${strings.leaderboardMetricLight}',
    };

    final String valueText = switch (widget.metric) {
      LeaderboardMetric.light => strings.digits(widget.row.score),
      LeaderboardMetric.streaks => strings.digits(widget.row.currentStreak),
    };

    final Widget content = Container(
      decoration: BoxDecoration(
        color: widget.isReader
            ? colors.ember.withValues(alpha: 0.08)
            : Colors.transparent,
        border: widget.isReader
            ? Border(
                left: direction == TextDirection.ltr
                    ? BorderSide(color: colors.emberInk, width: 3)
                    : BorderSide.none,
                right: direction == TextDirection.rtl
                    ? BorderSide(color: colors.emberInk, width: 3)
                    : BorderSide.none,
              )
            : null,
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: LeaderboardRowTile.rankWidth,
            child: Text(
              positionText,
              textAlign: TextAlign.center,
              style: arabicAware(
                EvaTypography.monoCaps(colors).copyWith(
                  fontSize: 11,
                  color: widget.isReader ? colors.emberInk : colors.ink2,
                ),
                direction,
              ),
            ),
          ),
          const SizedBox(width: EvaSpacing.sm),
          _CheerOrb(
            isVeiled: widget.isVeiled,
            isReader: widget.isReader,
            isCheered: widget.isCheered,
            initials: widget.row.initials,
            colors: colors,
          ),
          const SizedBox(width: EvaSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: arabicAware(
                    text.bodyMedium!.copyWith(
                      fontSize: 13.5,
                      fontWeight: widget.isReader
                          ? FontWeight.w700
                          : FontWeight.w600,
                      color: widget.isReader ? colors.emberInk : colors.ink,
                    ),
                    direction,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sublineText,
                  style: arabicAware(
                    EvaTypography.monoCaps(colors)
                        .copyWith(fontSize: 10.5, color: colors.ink2),
                    direction,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: EvaSpacing.md),
          Text(
            valueText,
            style: arabicAware(
              EvaTypography.monoCaps(colors).copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.emberInk,
              ),
              direction,
            ),
          ),
        ],
      ),
    );

    final bool isCheerable = !widget.isReader && widget.onCheer != null;

    final Widget row = Semantics(
      label: strings.leaderboardRowAnnouncement(
        widget.row,
        isReader: widget.isReader,
        isVeiled: widget.isVeiled,
        displayPosition: position,
      ),
      excludeSemantics: true,
      button: isCheerable,

      onTap: isCheerable ? widget.onCheer : null,
      child: isCheerable
          ? EvaFocusRing(
              radius: 0,
              child: EvaInk(
                onPressed: widget.onCheer,
                borderRadius: BorderRadius.zero,
                child: content,
              ),
            )
          : content,
    );

    final int? index = widget.entranceIndex;
    final AnimationController? controller = _entrance;
    if (index == null || controller == null) return row;
    if (MediaQuery.disableAnimationsOf(context)) return row;

    return AnimatedBuilder(
      animation: controller,
      builder: (BuildContext context, Widget? child) {
        final double t = _entranceProgress(controller, _delayMsFor(index));
        if (t >= 1) {
          return row;
        }
        return Opacity(
          opacity: t,

          alwaysIncludeSemantics: true,
          child: Transform.translate(
            offset: Offset(0, entranceRisePx * (1 - t)),
            child: child,
          ),
        );
      },
      child: row,
    );
  }
}

class _CheerOrb extends StatefulWidget {
  const _CheerOrb({
    required this.isVeiled,
    required this.isReader,
    required this.isCheered,
    required this.initials,
    required this.colors,
  });

  final bool isVeiled;
  final bool isReader;
  final bool isCheered;
  final String initials;
  final EvaColors colors;

  @override
  State<_CheerOrb> createState() => _CheerOrbState();
}

class _CheerOrbState extends State<_CheerOrb>
    with SingleTickerProviderStateMixin {
  static const Duration pulseDuration = Duration(milliseconds: 1000);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: pulseDuration,
  );

  @override
  void didUpdateWidget(_CheerOrb oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isCheered && !oldWidget.isCheered) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = widget.colors;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    final Widget orb = Container(
      width: LeaderboardRowTile.markSize,
      height: LeaderboardRowTile.markSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.isReader
            ? colors.ember.withValues(alpha: 0.2)
            : colors.surface,
        border: Border.all(
          color: widget.isCheered
              ? colors.emberInk
              : (widget.isReader ? colors.emberInk : colors.glassBorder),
          width: widget.isCheered ? 1.5 : 1.0,
        ),
      ),
      alignment: Alignment.center,
      child: widget.isVeiled && !widget.isReader
          ? FourPointedStar(size: 13, color: colors.ink2, outline: true)
          : Text(
              widget.initials,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: widget.isReader ? colors.emberInk : colors.ink,
              ),
            ),
    );

    if (reduceMotion) {
      return orb;
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = _controller.value;

        final bool isPulsing = _controller.isAnimating;
        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,

            boxShadow: isPulsing
                ? <BoxShadow>[
                    BoxShadow(
                      color: colors.ember.withValues(alpha: 0.5 * (1 - t)),
                      spreadRadius: 14 * t,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: <Widget>[
              child!,
              if (isPulsing && t < 0.6)
                Positioned.fill(
                  child: Center(
                    child: Opacity(
                      opacity: (1 - t / 0.6).clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(0, -12 * t),
                        child: Transform.scale(
                          scale: 0.5 + 1.1 * t,
                          child: FourPointedStar(
                            size: 14,
                            color: colors.emberInk,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
      child: orb,
    );
  }
}
