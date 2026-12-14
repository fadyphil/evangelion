import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/navigation/landing_route.dart';
import 'package:evangelion/core/navigation/role_access.dart';

enum RoleGuardDecision { allow, redirectToLanding }

class RoleGuard extends AutoRouteGuard {
  const RoleGuard(this._access, this._capability);

  final RoleAccess _access;

  final UserCapability _capability;

  RoleGuardDecision decideFor(UserRole role) =>
      _access.allowsRole(role, _capability)
      ? RoleGuardDecision.allow
      : RoleGuardDecision.redirectToLanding;

  ({RoleGuardDecision decision, String landingPath}) decideNow() {
    final UserRole role = _access.role;

    return (decision: decideFor(role), landingPath: landingRouteFor(role));
  }

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    final ({RoleGuardDecision decision, String landingPath}) outcome =
        decideNow();

    switch (outcome.decision) {
      case RoleGuardDecision.allow:
        resolver.resolveNext(true, reevaluateNext: false);
      case RoleGuardDecision.redirectToLanding:
        _redirectToLanding(resolver, router, outcome.landingPath);
    }
  }

  void _redirectToLanding(
    NavigationResolver resolver,
    StackRouter router,
    String path,
  ) {
    resolver.resolveNext(false, reevaluateNext: false);
    unawaited(router.replacePath<void>(path));
  }
}
