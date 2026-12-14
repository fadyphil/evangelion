import 'package:auto_route/auto_route.dart';

import 'package:evangelion/app/router/app_router.gr.dart';
import 'package:evangelion/app/router/auth_guard.dart';
import 'package:evangelion/app/router/role_guard.dart';
import 'package:evangelion/core/design_system/tokens/eva_motion.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/core/navigation/auth_status.dart';
import 'package:evangelion/core/navigation/role_access.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  AppRouter(this._authStatus, this._authChanges, this._roleAccess);

  final AuthStatus _authStatus;
  final ReevaluateListenable _authChanges;

  final RoleAccess _roleAccess;

  final AutoRouteObserver _observer = AutoRouteObserver();

  ReevaluateListenable get authChanges => _authChanges;

  @override
  RouteType get defaultRouteType => RouteType.custom(
    transitionsBuilder: EvaMotion.goneSlide,
    duration: EvaMotion.routeTransition,
    reverseDuration: EvaMotion.routeTransition,
  );

  @override
  RouterConfig<UrlState> config({
    DeepLinkTransformer? deepLinkTransformer,
    DeepLinkBuilder? deepLinkBuilder,
    String? navRestorationScopeId,
    WidgetBuilder? placeholder,
    NavigatorObserversBuilder? navigatorObservers,
    bool includePrefixMatches = !kIsWeb,
    bool Function(String? location)? neglectWhen,
    bool rebuildStackOnDeepLink = false,
    Listenable? reevaluateListenable,
    Clip clipBehavior = Clip.hardEdge,
  }) => super.config(
    deepLinkTransformer: deepLinkTransformer,
    deepLinkBuilder: deepLinkBuilder,
    navRestorationScopeId: navRestorationScopeId,
    placeholder: placeholder,
    navigatorObservers: () => <NavigatorObserver>[
      ...?navigatorObservers?.call(),
      _observer,
    ],
    includePrefixMatches: includePrefixMatches,
    neglectWhen: neglectWhen,
    rebuildStackOnDeepLink: rebuildStackOnDeepLink,
    reevaluateListenable: reevaluateListenable,
    clipBehavior: clipBehavior,
  );

  @override
  List<AutoRoute> get routes => <AutoRoute>[
    AutoRoute(path: AppRoutes.login, page: LoginRoute.page),

    AutoRoute(
      path: AppRoutes.home,
      page: DockShellRoute.page,
      guards: _guards,
      children: <AutoRoute>[
        AutoRoute(
          path: AppRoutes.homeTab,
          page: HomeRoute.page,
          guards: _guards,
        ),
        AutoRoute(
          path: AppRoutes.communionTab,
          page: CommunionRoute.page,
          guards: _guards,
        ),
        AutoRoute(
          path: AppRoutes.journeyTab,
          page: JourneyRoute.page,
          guards: _guards,
        ),
      ],
    ),

    AutoRoute(
      path: AppRoutes.reading,
      page: ReadingRoute.page,
      guards: _guards,
    ),
    AutoRoute(path: AppRoutes.quiz, page: QuizRoute.page, guards: _guards),
    AutoRoute(
      path: AppRoutes.settings,
      page: SettingsRoute.page,
      guards: _guards,
    ),

    AutoRoute(
      path: AppRoutes.servant,
      page: ServantHomeRoute.page,
      guards: _servantGuards(UserCapability.viewServantReport),
    ),
    AutoRoute(
      path: AppRoutes.servantReport,
      page: ServantReportRoute.page,
      guards: _servantGuards(UserCapability.viewServantReport),
    ),
    AutoRoute(
      path: AppRoutes.servantSchedule,
      page: ScheduleReadingRoute.page,
      guards: _servantGuards(UserCapability.scheduleReading),
    ),
    AutoRoute(
      path: AppRoutes.servantQuestions,
      page: QuestionAuthoringRoute.page,
      guards: _servantGuards(UserCapability.manageQuestions),
    ),

    RedirectRoute(path: AppRoutes.fallback, redirectTo: AppRoutes.home),
  ];

  List<AutoRouteGuard> get _guards => <AutoRouteGuard>[AuthGuard(_authStatus)];

  List<AutoRouteGuard> _servantGuards(UserCapability capability) =>
      <AutoRouteGuard>[
        AuthGuard(_authStatus),
        RoleGuard(_roleAccess, capability),
      ];

  @override
  void dispose() {
    _authChanges.dispose();
    super.dispose();
  }
}
