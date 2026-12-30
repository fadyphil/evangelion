import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

T? nextSelection<T>({
  required List<T> values,
  required T selected,
  required int step,
}) {
  if (values.isEmpty) return null;
  if (values.length == 1) return values.first;
  final int index = values.indexOf(selected);
  final int from = index < 0 ? (step > 0 ? -1 : values.length) : index;
  final int next = (from + step) % values.length;
  return values[(next + values.length) % values.length];
}

int selectionStepFor({
  required TextDirection direction,
  required bool logicalKeyForward,
}) => direction == TextDirection.ltr
    ? (logicalKeyForward ? 1 : -1)
    : (logicalKeyForward ? -1 : 1);

class SegmentedControl<T> extends StatefulWidget {
  const SegmentedControl({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.semanticLabel,
    this.labelFamilyOf,
    this.wide = false,
    super.key,
  });

  final bool wide;

  final String Function(T value)? labelFamilyOf;

  final List<T> values;

  final T selected;

  final String Function(T) labelOf;

  final String? semanticLabel;

  final ValueChanged<T> onChanged;

  static const double trackRadius = EvaRadii.chip;

  static const double trackPadding = 3;

  static const EdgeInsets segmentPadding = EdgeInsets.symmetric(
    horizontal: EvaSpacing.md,
    vertical: EvaSpacing.xs,
  );

  static const double wideLabelSize = 11;

  static const EdgeInsets wideSegmentPadding = EdgeInsets.symmetric(
    vertical: 12,
  );

  static const double labelTracking = 0.08;

  static const double wideLabelLetterSpacing = wideLabelSize * labelTracking;

  static const double segmentMinWidth = 44;

  static double wideTrackMinimumWidth(int count) => segmentMinWidth * count;

  static const Duration thumbDuration = Duration(milliseconds: 350);

  static const double thumbGlowBlur = 14;

  static const double thumbSheenBlur = 10;

  static const double thumbFillTop = 0.95;

  static const double thumbFillBottom = 0.72;

  static const double thumbGlowAlpha = 0.45;

  @override
  State<SegmentedControl<T>> createState() => _SegmentedControlState<T>();
}

class _SegmentedControlState<T> extends State<SegmentedControl<T>> {
  late List<GlobalKey> _segmentKeys = _keysFor(widget.values.length);

  final GlobalKey _trackKey = GlobalKey(debugLabel: 'segp.track');

  double? _thumbLeft;
  double? _thumbWidth;

  static List<GlobalKey> _keysFor(int count) => <GlobalKey>[
    for (int i = 0; i < count; i++) GlobalKey(debugLabel: 'segp.segment.$i'),
  ];

  bool get _animate => !MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureThumb());
  }

  @override
  void didUpdateWidget(SegmentedControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.values.length != widget.values.length) {
      _segmentKeys = _keysFor(widget.values.length);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _measureThumb());
  }

  void _measureThumb() {
    if (!mounted) return;
    final RenderObject? track = _trackKey.currentContext?.findRenderObject();
    if (track is! RenderBox || !track.hasSize) return;

    final int index = widget.values.indexOf(widget.selected);

    if (index < 0 || index >= _segmentKeys.length) return;

    final RenderObject? segment = _segmentKeys[index].currentContext
        ?.findRenderObject();
    if (segment is! RenderBox || !segment.hasSize) return;

    final Offset at = segment.localToGlobal(Offset.zero, ancestor: track);
    if (at.dx == _thumbLeft && segment.size.width == _thumbWidth) return;
    setState(() {
      _thumbLeft = at.dx;
      _thumbWidth = segment.size.width;
    });
  }

  void _move(int step) {
    final T? next = nextSelection<T>(
      values: widget.values,
      selected: widget.selected,
      step: step,
    );

    if (next == null) return;
    widget.onChanged(next);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final int? step = switch (key) {
      LogicalKeyboardKey.arrowRight => selectionStepFor(
        direction: rtl ? TextDirection.rtl : TextDirection.ltr,
        logicalKeyForward: true,
      ),
      LogicalKeyboardKey.arrowLeft => selectionStepFor(
        direction: rtl ? TextDirection.rtl : TextDirection.ltr,
        logicalKeyForward: false,
      ),
      _ => null,
    };
    if (step != null) {
      _move(step);
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.home && widget.values.isNotEmpty) {
      widget.onChanged(widget.values.first);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end && widget.values.isNotEmpty) {
      widget.onChanged(widget.values.last);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.values.isEmpty) {
      return const SizedBox.shrink();
    }
    final EvaColors colors = context.colors;

    final String controlLabel =
        widget.semanticLabel ??
        widget.labelOf(
          widget.values.contains(widget.selected)
              ? widget.selected
              : widget.values.first,
        );

    final List<Widget> segments = <Widget>[
      for (final (int i, T value) in widget.values.indexed)
        _Segment<T>(
          key: _segmentKeys[i],
          label: widget.labelOf(value),
          labelFamily: widget.labelFamilyOf?.call(value),
          selected: value == widget.selected,
          colors: colors,
          animate: _animate,
          wide: widget.wide,

          onTap: () => widget.onChanged(value),
        ),
    ];

    final Widget track = Container(
      padding: const EdgeInsets.all(SegmentedControl.trackPadding),
      decoration: BoxDecoration(
        color: colors.glassFill,
        borderRadius: BorderRadius.circular(SegmentedControl.trackRadius),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        key: _trackKey,
        children: <Widget>[
          if (_thumbLeft != null && _thumbWidth != null)
            AnimatedPositioned(
              left: _thumbLeft,
              top: 0,
              bottom: 0,
              width: _thumbWidth,
              duration: _animate
                  ? SegmentedControl.thumbDuration
                  : Duration.zero,

              curve: EvaMotion.interactiveCurve,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    SegmentedControl.trackRadius,
                  ),

                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      colors.ember.withValues(
                        alpha: SegmentedControl.thumbFillTop,
                      ),
                      colors.ember.withValues(
                        alpha: SegmentedControl.thumbFillBottom,
                      ),
                    ],
                  ),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: colors.ember.withValues(
                        alpha: SegmentedControl.thumbGlowAlpha,
                      ),
                      blurRadius: SegmentedControl.thumbGlowBlur,
                    ),

                    BoxShadow(
                      color: colors.emberSheen,
                      blurRadius: SegmentedControl.thumbSheenBlur,
                    ),
                  ],
                ),
              ),
            ),

          Row(
            mainAxisSize: widget.wide ? MainAxisSize.max : MainAxisSize.min,
            children: <Widget>[
              for (final Widget segment in segments)
                widget.wide
                    ? Expanded(child: segment)
                    : Flexible(child: segment),
            ],
          ),
        ],
      ),
    );

    return Semantics(
      container: true,

      label: controlLabel,
      child: EvaFocusRing(
        radius: SegmentedControl.trackRadius,
        onKeyEvent: _onKey,
        child: EvaInk(
          onPressed: () => _move(1),
          borderRadius: BorderRadius.circular(SegmentedControl.trackRadius),

          child: widget.wide
              ? ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: SegmentedControl.wideTrackMinimumWidth(
                      widget.values.length,
                    ),
                  ),
                  child: track,
                )
              : track,
        ),
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.labelFamily,
    required this.selected,
    required this.colors,
    required this.animate,
    required this.wide,
    required this.onTap,
    super.key,
  });

  final String label;

  final String? labelFamily;

  final bool selected;
  final EvaColors colors;
  final bool animate;

  final bool wide;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final Widget body = Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AnimatedDefaultTextStyle(
        duration: animate ? EvaMotion.screen : Duration.zero,
        curve: EvaMotion.baseCurve,

        style: arabicAware(
          EvaTypography.monoCaps(colors).copyWith(
            fontFamily: labelFamily,

            fontSize: wide ? SegmentedControl.wideLabelSize : null,

            letterSpacing: wide && !rtl
                ? SegmentedControl.wideLabelLetterSpacing
                : null,

            color: selected ? colors.onEmber : colors.ink2,

            fontWeight: FontWeight.w500,
          ),

          Directionality.of(context),
        ),
        child: Container(
          padding: wide
              ? SegmentedControl.wideSegmentPadding
              : SegmentedControl.segmentPadding,
          alignment: Alignment.center,

          child: Text(
            rtl ? label : label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );

    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(SegmentedControl.trackRadius),
      child: InkWell(
        onTap: onTap,

        canRequestFocus: false,
        borderRadius: BorderRadius.circular(SegmentedControl.trackRadius),
        child: body,
      ),
    );
  }
}
