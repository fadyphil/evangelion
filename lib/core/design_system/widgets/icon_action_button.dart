import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class IconActionButton extends StatefulWidget {
  const IconActionButton({
    required this.icon,
    required this.tooltip,
    required this.tooltipFamily,
    this.onPressed,
    this.size = 44,
    this.iconSize,
    this.pilled = false,
    this.lit = false,
    super.key,
  }) : assert(
         !lit || pilled,
         '`lit` is `.iconbtn.lit` (redesign.html:154) and there is no '
         '`.chev.lit` — the lit state is a property of the pill. Pass '
         '`pilled: true` as well, or drop `lit`.',
       );

  final IconData icon;

  final String tooltip;

  final String tooltipFamily;

  final VoidCallback? onPressed;

  final double size;

  final double? iconSize;

  final bool pilled;

  final bool lit;

  static const double pillSize = 30;

  static const double pillRimWidth = 1;

  static const double pillIconSize = 15;

  static const double pressedScale = 0.9;

  static const double litGlowBlur = 12;

  static const double litGlowAlpha = 0.35;

  static const double hoverRimAlpha = 0.5;

  static const double litRimAlpha = 0.6;

  static const Curve hoverCurve = Cubic(0.34, 1.56, 0.64, 1);

  @override
  State<IconActionButton> createState() => _IconActionButtonState();
}

class _IconActionButtonState extends State<IconActionButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final bool enabled = widget.onPressed != null;

    final bool animate = !MediaQuery.disableAnimationsOf(context);

    final bool gold = widget.lit || (_hovered && widget.pilled);

    final Border? rim = switch ((widget.lit, _hovered && widget.pilled)) {
      (true, _) => Border.all(
        color: colors.ember.withValues(alpha: IconActionButton.litRimAlpha),
      ),
      (false, true) => Border.all(
        color: colors.ember.withValues(alpha: IconActionButton.hoverRimAlpha),
      ),

      (false, false) =>
        widget.pilled ? Border.all(color: colors.glassBorder) : null,
    };

    final Icon icon = Icon(
      widget.icon,
      size:
          widget.iconSize ??
          (widget.pilled
              ? IconActionButton.pillIconSize
              : widget.size * 0.4545),

      color: switch ((enabled, gold, _hovered, widget.pilled)) {
        (false, _, _, _) => colors.ink3,
        (_, true, _, _) => colors.emberInk,
        (_, _, true, false) => colors.ink,
        _ => colors.ink2,
      },
    );

    return MouseRegion(
      onEnter: (PointerEnterEvent _) => _setHovered(true),
      onExit: (PointerExitEvent _) => _setHovered(false),
      child: Tooltip(
        message: widget.tooltip,

        textStyle: TextStyle(fontFamily: widget.tooltipFamily),
        child: Semantics(
          button: true,
          enabled: enabled,

          label: widget.tooltip,
          excludeSemantics: true,

          onTap: enabled ? widget.onPressed : null,
          child: EvaFocusRing(
            enabled: enabled,

            child: EvaInk(
              onPressed: widget.onPressed,
              onHighlightChanged: _setPressed,

              borderRadius: BorderRadius.circular(EvaRadii.button),
              child: AnimatedScale(
                scale: (widget.pilled || true) && _pressed
                    ? IconActionButton.pressedScale
                    : 1,
                duration: animate ? EvaMotion.base : Duration.zero,
                curve: IconActionButton.hoverCurve,
                child: SizedBox(
                  width: widget.size,
                  height: widget.size,
                  child: Center(
                    child: widget.pilled
                        ? AnimatedContainer(
                            duration: animate ? EvaMotion.base : Duration.zero,
                            curve: IconActionButton.hoverCurve,
                            width: IconActionButton.pillSize,
                            height: IconActionButton.pillSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: rim,

                              boxShadow: widget.lit
                                  ? <BoxShadow>[
                                      BoxShadow(
                                        color: colors.ember.withValues(
                                          alpha: IconActionButton.litGlowAlpha,
                                        ),
                                        blurRadius:
                                            IconActionButton.litGlowBlur,
                                      ),
                                    ]
                                  : const <BoxShadow>[],
                            ),
                            child: icon,
                          )
                        : icon,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }
}
