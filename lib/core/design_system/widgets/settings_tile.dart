import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/gestures.dart' show PointerEnterEvent, PointerExitEvent;
import 'package:material_ui/material_ui.dart';

class SettingsTile extends StatefulWidget {
  const SettingsTile({
    required this.title,
    required this.trailing,
    this.onTap,
    this.stacked = false,
    super.key,
  });

  final bool stacked;

  final String title;

  final Widget trailing;

  final VoidCallback? onTap;

  static const double radius = EvaRadii.button;

  static const double minHeight = 56;

  static const double verticalPadding = 15;

  static const double horizontalPadding = EvaSpacing.xs;

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: horizontalPadding,
    vertical: verticalPadding,
  );

  static const double contentFloor = minHeight - 2 * verticalPadding;

  static const double titleSize = 14.5;

  static const double hairlineAlpha = 0.06;

  static const double renderedFloor = minHeight + 1;

  static const double hoverShift = 4;

  static const Duration hoverDuration = EvaMotion.base;

  @override
  State<SettingsTile> createState() => _SettingsTileState();
}

class _SettingsTileState extends State<SettingsTile> {
  bool _hovered = false;

  void _setHovered(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final bool interactive = widget.onTap != null;

    final bool animate = !MediaQuery.disableAnimationsOf(context);

    final Widget title = ExcludeSemantics(
      child: AnimatedDefaultTextStyle(
        duration: animate ? SettingsTile.hoverDuration : Duration.zero,
        curve: EvaMotion.baseCurve,

        style: arabicAware(
          Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontSize: SettingsTile.titleSize,
            color: _hovered ? colors.emberInk : colors.ink,
          ),
          Directionality.of(context),
        ),
        child: Text(widget.title),
      ),
    );

    final Widget row = AnimatedContainer(
      duration: animate ? SettingsTile.hoverDuration : Duration.zero,
      curve: EvaMotion.baseCurve,
      transform: Matrix4.translationValues(
        SettingsTile.hoverShift * (_hovered ? 1 : 0),
        0,
        0,
      ),

      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colors.ink.withValues(alpha: SettingsTile.hairlineAlpha),
          ),
        ),
      ),
      child: Padding(
        padding: SettingsTile.padding,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: SettingsTile.contentFloor,
          ),

          child: widget.stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    title,

                    const SizedBox(height: EvaSpacing.md),
                    widget.trailing,
                  ],
                )
              : Row(
                  children: <Widget>[
                    Expanded(child: title),
                    const SizedBox(width: EvaSpacing.md),
                    widget.trailing,
                  ],
                ),
        ),
      ),
    );

    if (!interactive) {
      return _wrapHover(row);
    }

    return _wrapHover(
      Semantics(
        button: true,
        label: widget.title,

        child: EvaFocusRing(
          radius: 0,
          child: EvaInk(
            onPressed: widget.onTap,

            borderRadius: BorderRadius.zero,
            child: row,
          ),
        ),
      ),
    );
  }

  Widget _wrapHover(Widget child) => MouseRegion(
    onEnter: (PointerEnterEvent _) => _setHovered(true),
    onExit: (PointerExitEvent _) => _setHovered(false),
    child: child,
  );
}
