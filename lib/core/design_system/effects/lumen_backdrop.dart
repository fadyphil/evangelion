import 'package:evangelion/core/design_system/effects/lumen_background.dart';
import 'package:evangelion/core/design_system/tokens/eva_colors.dart';
import 'package:flutter/widgets.dart';

class LumenBackdrop extends StatelessWidget {
  const LumenBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LumenBackdropScope(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          ColoredBox(color: context.colors.canvas),

          const LumenBackground(),
          child,
        ],
      ),
    );
  }
}

class LumenBackdropScope extends InheritedWidget {
  const LumenBackdropScope({required super.child, super.key});

  static bool isPresent(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LumenBackdropScope>() != null;

  @override
  bool updateShouldNotify(LumenBackdropScope oldWidget) => false;
}
