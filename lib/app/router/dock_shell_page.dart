import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/router/app_router.gr.dart';
import 'package:evangelion/app/settings_handle.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/ritual_haptic.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/core/navigation/dock_tabs.dart';
import 'package:evangelion/features/dock/presentation/widgets/lumen_dock.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class DockShellPage extends StatelessWidget {
  const DockShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: <PageRouteInfo>[HomeRoute(), CommunionRoute(), JourneyRoute()],

      homeIndex: DockTabs.home,

      duration: EvaMotion.tabTransition,

      transitionBuilder: EvaMotion.tabSwap,
      builder: (BuildContext context, Widget child) {
        final TabsRouter tabs = AutoTabsRouter.of(context);

        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            child,
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: LumenDock(
                items: _items(context),
                activeIndex: _slotForTab(tabs.activeIndex),
                onSelect: (int slot) => _select(context, tabs, slot),
              ),
            ),
          ],
        );
      },
    );
  }

  List<LumenDockItem> _items(BuildContext context) => <LumenDockItem>[
    LumenDockItem(
      label: context.l10n.dockHome,
      glyph: const Icon(Icons.home_outlined, size: _iconSize),
    ),
    LumenDockItem(
      label: context.l10n.dockRead,
      glyph: const Icon(Icons.auto_stories_outlined, size: _iconSize),
    ),
    LumenDockItem(
      label: context.l10n.dockBoard,
      glyph: const Icon(Icons.emoji_events_outlined, size: _iconSize),
    ),
    LumenDockItem(
      label: context.l10n.dockJourney,
      glyph: const Icon(Icons.person_outline, size: _iconSize),
    ),
  ];

  static const double _iconSize = 20;

  static int _slotForTab(int tabIndex) => switch (tabIndex) {
    DockTabs.home => 0,
    DockTabs.communion => 2,
    DockTabs.journey => 3,
    _ => -1,
  };

  void _select(BuildContext context, TabsRouter tabs, int slot) {
    fireRitualHaptic(RitualHaptic.dockTap, enabled: ritualHapticsEnabled());

    final VoidCallback action = switch (slot) {
      0 => () => tabs.setActiveIndex(DockTabs.home),
      1 => () => unawaited(context.router.root.pushPath(AppRoutes.reading)),
      2 => () => tabs.setActiveIndex(DockTabs.communion),
      3 => () => tabs.setActiveIndex(DockTabs.journey),
      _ => throw ArgumentError.value(slot, 'slot', 'the dock has five slots'),
    };
    action();
  }
}
