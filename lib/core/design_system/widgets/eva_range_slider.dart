import 'dart:math' as math;

import 'package:evangelion/core/common/ranges.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class EvaRangeSlider extends StatelessWidget {
  const EvaRangeSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.semanticLabel,
    this.step = 1,
    this.valueLabel,
    super.key,
  }) : assert(min <= max, 'a range needs min <= max, got $min…$max');

  final int value;

  final int min;

  final int max;

  final ValueChanged<int> onChanged;

  final String semanticLabel;

  final int step;

  final String? valueLabel;

  static const double trackWidth = 120;

  static const double trackHeight = 3;

  static const double trackRadius = 3;

  static const double trackAlphaDark = 0.14;

  static const double trackAlphaLight = 0.18;

  static const double thumbSize = 15;

  static const double thumbGlowAlpha = 0.7;

  static const double thumbGlowBlur = 10;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final int current = steppedRangeValue(value, min, max, step);
    final int increased = steppedRangeValue(
      current + (step < 1 ? 1 : step),
      min,
      max,
      step,
    );
    final int decreased = steppedRangeValue(
      current - (step < 1 ? 1 : step),
      min,
      max,
      step,
    );
    final double trackAlpha = Theme.of(context).brightness == Brightness.dark
        ? EvaRangeSlider.trackAlphaDark
        : EvaRangeSlider.trackAlphaLight;
    return Semantics(
      slider: true,
      label: semanticLabel,
      value: valueLabel ?? '$current',
      increasedValue: '$increased',
      decreasedValue: '$decreased',
      onIncrease: increased > current ? () => onChanged(increased) : null,
      onDecrease: decreased < current ? () => onChanged(decreased) : null,

      excludeSemantics: true,
      child: EvaFocusRing(
        radius: EvaRadii.chip,
        onKeyEvent: (FocusNode node, KeyEvent event) =>
            _onKey(context, event, current),
        child: Builder(
          builder: (BuildContext context) => Focus(
            focusNode: EvaFocusRingScope.of(context).node,
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final double available = constraints.hasBoundedWidth
                    ? constraints.maxWidth
                    : EvaRangeSlider.trackWidth;
                final double width = math.min(
                  EvaRangeSlider.trackWidth,
                  available,
                );
                final double travel = math.max(
                  0,
                  width - EvaRangeSlider.thumbSize,
                );

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragUpdate: (DragUpdateDetails details) {
                    onChanged(
                      valueForOffset(
                        dx:
                            details.localPosition.dx -
                            EvaRangeSlider.thumbSize / 2,
                        travel: travel,
                        min: min,
                        max: max,
                        step: step,
                      ),
                    );
                  },
                  child: SizedBox(
                    width: width,
                    height: EvaRangeSlider.thumbSize,
                    child: Stack(
                      children: <Widget>[
                        Positioned(
                          left: 0,
                          right: 0,
                          top:
                              (EvaRangeSlider.thumbSize -
                                  EvaRangeSlider.trackHeight) /
                              2,
                          height: EvaRangeSlider.trackHeight,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors.ink.withValues(alpha: trackAlpha),
                              borderRadius: BorderRadius.circular(
                                EvaRangeSlider.trackRadius,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: offsetForValue(
                            value: current,
                            min: min,
                            max: max,
                            travel: travel,
                          ),
                          top: 0,
                          width: EvaRangeSlider.thumbSize,
                          height: EvaRangeSlider.thumbSize,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors.ember,
                              shape: BoxShape.circle,
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: colors.ember.withValues(
                                    alpha: EvaRangeSlider.thumbGlowAlpha,
                                  ),
                                  blurRadius: EvaRangeSlider.thumbGlowBlur,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  KeyEventResult _onKey(BuildContext context, KeyEvent event, int current) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    final TextDirection direction = Directionality.of(context);
    final int? sign = switch (key) {
      LogicalKeyboardKey.arrowRight => selectionStepFor(
        direction: direction,
        logicalKeyForward: true,
      ),
      LogicalKeyboardKey.arrowLeft => selectionStepFor(
        direction: direction,
        logicalKeyForward: false,
      ),
      _ => null,
    };
    if (sign != null) {
      final int granularity = step < 1 ? 1 : step;
      onChanged(
        steppedRangeValue(
          sign < 0 ? current - granularity : current + granularity,
          min,
          max,
          step,
        ),
      );
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.home) {
      onChanged(steppedRangeValue(min, min, max, step));
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      onChanged(steppedRangeValue(max, min, max, step));
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }
}
