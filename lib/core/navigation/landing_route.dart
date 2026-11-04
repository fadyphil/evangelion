import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/navigation/app_routes.dart';

String landingRouteFor(UserRole role) => switch (role) {
  UserRole.kid => AppRoutes.home,
  UserRole.viewerServant || UserRole.adminServant => AppRoutes.servant,
};
