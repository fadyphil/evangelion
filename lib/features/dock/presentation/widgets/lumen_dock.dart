library;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class LumenDockItem {
  const LumenDockItem({
    required this.label,
    required this.glyph,
    this.semanticLabel,
  });

  final String label;
  final Widget glyph;
  final String? semanticLabel;
}

class LumenDock extends StatelessWidget {
  const LumenDock({
    required this.items,
    required this.activeIndex,
    required this.onSelect,
    super.key,
  });

  final List<LumenDockItem> items;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  static const double height = 78;
  static const double topRadius = 26;
  static const double paddingTop = 10;
  static const double paddingHorizontal = 6;
  static const double paddingBottom = 16;
  static const double slotGap = 7;
  static const double zoneHeight = 32;
  static const double iconSize = 20;
  static const double labelSize = 10.5;
  static const double labelTrackingEm = 0.02;
  static const double beamWidth = 2;
  static const double beamHeight = 14;
  static const double hairlineHeight = 1.5;
  static const double hairlineInset = 0.12;
  static const double blurSigma = 22;
  static const double backgroundAlphaDark = 0.86;
  static const double backgroundAlphaLight = 0.74;

  @override
  Widget build(BuildContext context) {
    Theme.of(context).brightness == Brightness.light;

    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          paddingHorizontal,
          paddingTop,
          paddingHorizontal,
          paddingBottom,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int index = 0; index < items.length; index++)
              Expanded(
                child: _LumenDockSlot(
                  item: items[index],
                  active: index == activeIndex,
                  onTap: () => onSelect(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LumenDockSlot extends StatefulWidget {
  const _LumenDockSlot({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final LumenDockItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  State<_LumenDockSlot> createState() => _LumenDockSlotState();
}

class _LumenDockSlotState extends State<_LumenDockSlot> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.active,

      label: widget.item.semanticLabel ?? widget.item.label,
      child: EvaFocusRing(
        child: EvaInk(
          onPressed: widget.onTap,
          onHighlightChanged: (bool pressed) {
            if (pressed == _pressed) return;
            setState(() => _pressed = pressed);
          },
          child: _LumenSlotScope(
            active: widget.active,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LumenDock.slotGap,
              children: <Widget>[
                SizedBox(
                  height: LumenDock.zoneHeight,
                  child: Center(child: widget.item.glyph),
                ),
                Text(
                  widget.item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: widget.active ? context.colors.ember : null,
                    fontFamily: arabicAware(
                      const TextStyle(fontFamily: EvaTypography.uiFamily),
                      Directionality.of(context),
                    ).fontFamily,
                    fontSize: LumenDock.labelSize,

                    fontWeight: widget.active
                        ? FontWeight.w600
                        : FontWeight.w500,

                    letterSpacing:
                        Directionality.of(context) == TextDirection.rtl
                        ? 0
                        : LumenDock.labelTrackingEm * LumenDock.labelSize,

                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LumenSlotScope extends InheritedWidget {
  const _LumenSlotScope({required this.active, required super.child});

  final bool active;

  @override
  bool updateShouldNotify(_LumenSlotScope oldWidget) =>
      oldWidget.active != active;
}
