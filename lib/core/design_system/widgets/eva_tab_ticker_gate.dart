import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

class EvaTabTickerGate extends StatelessWidget {
  const EvaTabTickerGate({
    required this.tabIndex,
    required this.child,
    super.key,
  });

  final int tabIndex;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final TabsRouterScope? scope = TabsRouterScope.of(context);
    if (scope == null) {
      return child;
    }
    final TabsRouter router = scope.controller;
    return ListenableBuilder(
      listenable: router,

      child: child,
      builder: (BuildContext context, Widget? inner) => TickerMode(
        enabled: router.activeIndex == tabIndex,
        child: inner ?? child,
      ),
    );
  }
}
