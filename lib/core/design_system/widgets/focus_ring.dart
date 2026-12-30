import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class EvaFocusRingSpec {
  const EvaFocusRingSpec({required this.width, required this.color});

  final double width;

  final Color color;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EvaFocusRingSpec && other.width == width && other.color == color;

  @override
  int get hashCode => Object.hash(width, color);

  @override
  String toString() => 'EvaFocusRingSpec(width: $width, color: $color)';
}

EvaFocusRingSpec evaFocusRingSpec(EvaColors colors) =>
    EvaFocusRingSpec(width: 2, color: colors.ember.withValues(alpha: 0.40));

Border evaFocusRingBorder(EvaColors colors) =>
    Border.all(color: evaFocusRingSpec(colors).color, width: 2);

class EvaFocusRing extends StatefulWidget {
  const EvaFocusRing({
    required this.child,
    this.idleBorder,
    this.radius = EvaRadii.button,
    this.enabled = true,
    this.onKeyEvent,
    super.key,
  });

  final Widget child;

  final Border? idleBorder;

  final double radius;

  final bool enabled;

  final KeyEventResult Function(FocusNode node, KeyEvent event)? onKeyEvent;

  @override
  State<EvaFocusRing> createState() => _EvaFocusRingState();
}

class _EvaFocusRingState extends State<EvaFocusRing> {
  late final FocusNode _node = FocusNode(
    debugLabel: 'EvaFocusRing',
    canRequestFocus: widget.enabled,
  );

  @override
  void didUpdateWidget(EvaFocusRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) {
      _node.canRequestFocus = widget.enabled;
    }
    if (oldWidget.onKeyEvent != widget.onKeyEvent) {
      _node.onKeyEvent = widget.onKeyEvent;
    }
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(widget.radius);

    _node.onKeyEvent = widget.onKeyEvent;
    return ListenableBuilder(
      listenable: _node,
      builder: (BuildContext context, Widget? child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          border: _node.hasFocus
              ? evaFocusRingBorder(context.colors)
              : widget.idleBorder,
        ),
        child: child,
      ),

      child: EvaFocusRingScope(
        node: _node,
        enabled: widget.enabled,
        child: widget.child,
      ),
    );
  }
}

class EvaFocusRingScope extends InheritedWidget {
  const EvaFocusRingScope({
    required this.node,
    required this.enabled,
    required super.child,
    super.key,
  });

  final FocusNode node;

  final bool enabled;

  static EvaFocusRingScope of(BuildContext context) {
    final EvaFocusRingScope? scope = context
        .dependOnInheritedWidgetOfExactType<EvaFocusRingScope>();
    assert(
      scope != null,
      'EvaInk must be a descendant of EvaFocusRing — without it this control has '
      'no focus node, so it is unreachable by keyboard and gets no §14 ring.',
    );
    return scope!;
  }

  @override
  bool updateShouldNotify(EvaFocusRingScope oldWidget) =>
      node != oldWidget.node || enabled != oldWidget.enabled;
}

class EvaInk extends StatelessWidget {
  const EvaInk({
    required this.onPressed,
    required this.child,
    this.borderRadius,
    this.onHighlightChanged,
    super.key,
  });

  final VoidCallback? onPressed;

  final Widget child;

  final BorderRadius? borderRadius;

  final ValueChanged<bool>? onHighlightChanged;

  @override
  Widget build(BuildContext context) {
    final EvaFocusRingScope scope = EvaFocusRingScope.of(context);
    assert(
      onPressed != null || !scope.enabled,
      'EvaInk is disabled (onPressed == null) but its EvaFocusRing is enabled. '
      'Pass enabled: onPressed != null to the ring so a disabled control is '
      'skipped by Tab and never draws a ring.',
    );
    return Material(
      type: MaterialType.transparency,
      borderRadius: borderRadius,
      child: InkWell(
        onTap: onPressed,
        onHighlightChanged: onHighlightChanged,

        focusNode: scope.node,
        canRequestFocus: scope.enabled,
        borderRadius: borderRadius,
        child: child,
      ),
    );
  }
}
