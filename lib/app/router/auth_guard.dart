import 'package:auto_route/auto_route.dart';

import 'package:evangelion/app/router/app_router.gr.dart';
import 'package:evangelion/core/navigation/auth_status.dart';

import 'package:evangelion/features/auth/presentation/pages/login_page.dart';

enum GuardDecision { allow, redirectToLogin }

class AuthGuard extends AutoRouteGuard {
  const AuthGuard(this._status);

  final AuthStatus _status;

  GuardDecision decide() => _status.isAuthenticated
      ? GuardDecision.allow
      : GuardDecision.redirectToLogin;

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    switch (decide()) {
      case GuardDecision.allow:
        resolver.resolveNext(true, reevaluateNext: false);
      case GuardDecision.redirectToLogin:
        _redirectToLogin(resolver);
    }
  }

  void _redirectToLogin(NavigationResolver resolver) {
    var resumed = false;
    resolver.redirectUntil(
      LoginRoute(
        onResult: (LoginOutcome outcome) {
          if (resumed) {
            return;
          }
          resumed = true;

          if (resolver.isResolved) {
            return;
          }
          resolver.resolveNext(
            outcome == LoginOutcome.signedIn,
            reevaluateNext: false,
          );
        },
      ),
    );
  }
}
