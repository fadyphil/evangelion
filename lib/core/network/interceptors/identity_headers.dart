import 'package:dio/dio.dart';

final class IdentityHeadersInterceptor extends Interceptor {
  IdentityHeadersInterceptor({
    required this.userId,
    required this.role,
    this.groupId = defaultGroupId,
  });

  final String userId;

  final int groupId;

  final String Function() role;

  static const String userIdHeader = 'X-User-Id';
  static const String groupIdHeader = 'X-Group-Id';
  static const String roleHeader = 'X-User-Role';

  static const int defaultGroupId = 3;

  static const String defaultRole = 'kid';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers[userIdHeader] = userId;
    options.headers[groupIdHeader] = groupId.toString();

    options.headers[roleHeader] = role();

    handler.next(options);
  }
}

bool isValidUserId(String value) => _uuid.hasMatch(value);

final RegExp _uuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
  r'[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);
