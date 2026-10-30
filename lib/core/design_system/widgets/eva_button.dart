import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart' show PointerEnterEvent, PointerExitEvent;
import 'package:flutter/material.dart';

enum EvaButtonVariant { primary, secondary, ghost }

@immutable
class EvaButtonStyle {
  const EvaButtonStyle({
    required this.background,
    required this.pressedBackground,
    required this.hoverBackground,
    required this.foreground,
    required this.hoverForeground,
    required this.border,
    required this.hoverBorder,
    required this.glow,
    required this.pressedGlow,
  });

  final Color background;
  final Color pressedBackground;
  final Color hoverBackground;
  final Color foreground;
  final Color hoverForeground;
  final Border? border;
  final Border? hoverBorder;
  final List<BoxShadow> glow;
  final List<BoxShadow> pressedGlow;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvaButtonStyle &&
          other.background == background &&
          other.pressedBackground == pressedBackground &&
          other.hoverBackground == hoverBackground &&
          other.foreground == foreground &&
          other.hoverForeground == hoverForeground &&
          other.border == border &&
          other.hoverBorder == hoverBorder &&
          listEquals(other.glow, glow) &&
          listEquals(other.pressedGlow, pressedGlow);

  @override
  int get hashCode => Object.hash(
    background,
    pressedBackground,
    hoverBackground,
    foreground,
    hoverForeground,
    border,
    hoverBorder,
    Object.hashAll(glow),
    Object.hashAll(pressedGlow),
  );
}

EvaButtonStyle resolveButtonStyle({
  required EvaButtonVariant variant,
  required EvaColors colors,
}) => switch (variant) {
  EvaButtonVariant.primary => EvaButtonStyle(
    background: colors.ember,

    pressedBackground: colors.emberDeep,

    hoverBackground: colors.ember,
    foreground: colors.onEmber,

    hoverForeground: colors.onEmber,

    border: null,
    hoverBorder: null,

    glow: <BoxShadow>[
      BoxShadow(color: colors.ember.withValues(alpha: 0.35), blurRadius: 28),
      BoxShadow(
        color: colors.ember.withValues(alpha: 0.25),
        offset: const Offset(0, 4),
        blurRadius: 14,
      ),
    ],

    pressedGlow: const <BoxShadow>[],
  ),
  EvaButtonVariant.secondary => EvaButtonStyle(
    background: Colors.transparent,
    pressedBackground: Colors.transparent,

    hoverBackground: colors.ember.withValues(alpha: 0.12),

    foreground: colors.emberInk,

    hoverForeground: colors.emberInk,

    border: Border.all(
      color: colors.emberInk.withValues(alpha: kEvaButtonGoldRimAlpha),
    ),

    hoverBorder: Border.all(
      color: colors.emberInk.withValues(alpha: kEvaButtonGoldRimAlpha),
    ),
    glow: const <BoxShadow>[],
    pressedGlow: const <BoxShadow>[],
  ),
  EvaButtonVariant.ghost => EvaButtonStyle(
    background: Colors.transparent,
    pressedBackground: Colors.transparent,

    hoverBackground: Colors.transparent,

    foreground: colors.ink2,

    hoverForeground: colors.emberInk,

    border: Border.all(color: colors.glassBorder),

    hoverBorder: Border.all(color: colors.glassBorder),
    glow: const <BoxShadow>[],
    pressedGlow: const <BoxShadow>[],
  ),
};

const double kEvaButtonRadius = EvaRadii.chip;

const double kEvaButtonGoldRimAlpha = 0.55;

const double kEvaButtonHeight = 52;

const double kEvaButtonDisabledOpacity = 0.45;

const double kEvaButtonChevronSize = 16;

const Duration kEvaButtonRipplePeriod = Duration(milliseconds: 2400);

const double kEvaButtonRippleStartScale = 1;
const double kEvaButtonRippleEndScale = 1.6;
const double kEvaButtonRippleStartOpacity = 0.8;

const double kEvaButtonRippleWidth = 1.5;
const double kEvaButtonRippleAlpha = 0.65;

({double scale, double opacity}) evaButtonRippleAt(double phase) {
  final double t = phase.clamp(0.0, 1.0);
  return (
    scale:
        kEvaButtonRippleStartScale +
        (kEvaButtonRippleEndScale - kEvaButtonRippleStartScale) * t,
    opacity: kEvaButtonRippleStartOpacity * (1 - t),
  );
}

double evaButtonRipplePhase(double elapsedSeconds) =>
    (elapsedSeconds * 1000 / kEvaButtonRipplePeriod.inMilliseconds) % 1.0;

class EvaButton extends StatefulWidget {
  const EvaButton({
    required this.label,
    this.onPressed,
    this.variant = EvaButtonVariant.primary,
    this.icon,
    this.trailingChevron = false,
    this.expanded = true,
    this.height = kEvaButtonHeight,
    this.semanticLabel,
    required this.labelFamily,
    super.key,
  });

  final String label;

  final VoidCallback? onPressed;

  final EvaButtonVariant variant;

  final IconData? icon;

  final bool trailingChevron;

  final bool expanded;

  final double height;

  final String? semanticLabel;

  final String labelFamily;

  @override
  State<EvaButton> createState() => _EvaButtonState();
}

class _EvaButtonState extends State<EvaButton> {
  bool _pressed = false;

  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final EvaButtonStyle style = resolveButtonStyle(
      variant: widget.variant,
      colors: colors,
    );
    final bool enabled = widget.onPressed != null;

    final bool animate = !MediaQuery.disableAnimationsOf(context);

    final EvaButtonStyle shown = switch ((_hovered, enabled, _pressed)) {
      (false, _, true) => style,
      (true, true, false) => EvaButtonStyle(
        background: style.hoverBackground,
        pressedBackground: style.hoverBackground,
        hoverBackground: style.hoverBackground,
        foreground: style.hoverForeground,
        hoverForeground: style.hoverForeground,
        border: style.hoverBorder,
        hoverBorder: style.hoverBorder,
        glow: style.glow,
        pressedGlow: style.pressedGlow,
      ),
      _ => style,
    };

    final Widget? leading = switch (widget.icon) {
      final IconData glyph => Padding(
        padding: const EdgeInsets.only(right: EvaSpacing.sm),
        child: Icon(
          glyph,
          size: kEvaButtonChevronSize + EvaSpacing.xs,
          color: shown.foreground,
        ),
      ),
      null => null,
    };

    final Widget text = Text(
      widget.label,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,

      style: switch (widget.variant) {
        EvaButtonVariant.primary => _labelStyle(
          context,
          shown.foreground,
          FontWeight.w700,
        ),

        EvaButtonVariant.secondary => _labelStyle(
          context,
          shown.foreground,
          FontWeight.w600,
        ),

        EvaButtonVariant.ghost => _labelStyle(
          context,
          shown.foreground,
          FontWeight.w500,
        ),
      },
    );

    final Widget? trailing = widget.trailingChevron
        ? Padding(
            padding: const EdgeInsets.only(left: EvaSpacing.xs),
            child: Icon(
              Icons.chevron_right,
              size: kEvaButtonChevronSize,
              color: colors.emberInk,
            ),
          )
        : null;

    final Widget label = leading == null && trailing == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ?leading,
              Flexible(child: text),
              ?trailing,
            ],
          );

    final Widget content = DefaultTextStyle.merge(
      style: TextStyle(color: shown.foreground),
      child: label,
    );

    final bool rippled =
        animate && enabled && widget.variant == EvaButtonVariant.primary;

    final Listenable? repaint = rippled
        ? NeuralMotionScope.of(context).repaint
        : null;

    final Widget body = AnimatedContainer(
      duration: animate ? EvaMotion.fast : Duration.zero,
      curve: EvaMotion.fastCurve,
      width: widget.expanded ? double.infinity : null,
      height: widget.height,
      padding: const EdgeInsets.symmetric(horizontal: EvaSpacing.xl),

      alignment: widget.expanded ? Alignment.center : null,
      decoration: BoxDecoration(
        color: _pressed ? shown.pressedBackground : shown.background,

        borderRadius: const BorderRadius.all(Radius.circular(kEvaButtonRadius)),

        boxShadow: _pressed ? shown.pressedGlow : shown.glow,
      ),

      child: Center(child: content),
    );

    return MouseRegion(
      onEnter: (PointerEnterEvent _) => _setHovered(true),
      onExit: (PointerExitEvent _) => _setHovered(false),
      child: Semantics(
        button: true,
        enabled: enabled,
        label: widget.semanticLabel ?? widget.label,

        excludeSemantics: true,

        onTap: enabled ? widget.onPressed : null,
        child: EvaFocusRing(
          enabled: enabled,
          idleBorder: shown.border,

          radius: kEvaButtonRadius,
          child: EvaInk(
            onPressed: widget.onPressed,

            borderRadius: const BorderRadius.all(
              Radius.circular(kEvaButtonRadius),
            ),
            onHighlightChanged: (bool value) {
              if (value == _pressed) return;
              setState(() => _pressed = value);
            },
            child: body,
          ),
        ),
      ),
    );
  }

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  TextStyle _labelStyle(
    BuildContext context,
    Color foreground,
    FontWeight weight,
  ) => Theme.of(context).textTheme.titleMedium!.copyWith(
    color: foreground,
    fontWeight: weight,

    fontFamily: widget.labelFamily,
  );
}

class _RippleRing extends StatelessWidget {
  const _RippleRing({required this.colors});

  final EvaColors colors;

  @override
  Widget build(BuildContext context) {
    final ({double scale, double opacity}) ring = evaButtonRippleAt(
      evaButtonRipplePhase(NeuralMotionScope.of(context).lumen.seconds),
    );
    return Transform.scale(
      scale: ring.scale,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(
            Radius.circular(kEvaButtonRadius),
          ),

          border: Border.all(
            color: colors.emberInk.withValues(
              alpha: kEvaButtonRippleAlpha * ring.opacity,
            ),
            width: kEvaButtonRippleWidth,
          ),
        ),
      ),
    );
  }
}
