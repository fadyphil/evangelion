import 'package:dio/dio.dart';
import 'package:evangelion/core/network/interceptors/identity_headers.dart';

Dio buildApiDio({
  required String baseUrl,
  required IdentityHeadersInterceptor identity,
  required Duration connectTimeout,
  required Duration receiveTimeout,
}) {
  if (!isUsableBaseUrl(baseUrl)) {
    throw ArgumentError.value(
      baseUrl,
      'baseUrl',
      'must be an absolute http(s) URL with a host and no trailing slash. '
          'The /api/v1 prefix is not part of it — endpoint paths carry that. '
          'Received "$baseUrl".',
    );
  }
  if (!isValidUserId(identity.userId)) {
    throw ArgumentError.value(
      identity.userId,
      'identity.userId',
      'X-User-Id must be a UUID. The deployed backend does not validate the '
          'header\'s presence — absent is a 400, empty is a 401 — and its '
          'database is a uuid column, so a non-UUID is a 500. The local '
          'backend\'s in-memory fallback accepted one with 200 and echoed it '
          'back, which is why this check was once a nicety. It is not one '
          'now: a malformed id here would be a server fault rather than a '
          'message anybody can show. Received "${identity.userId}".',
    );
  }

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: connectTimeout,
      receiveTimeout: connectTimeout > receiveTimeout
          ? connectTimeout
          : receiveTimeout,

      contentType: Headers.jsonContentType,
    ),
  )..interceptors.add(identity);
  return dio;
}

bool isUsableBaseUrl(String baseUrl) {
  final Uri? parsed = Uri.tryParse(baseUrl);
  if (parsed == null) {
    return false;
  }
  return (parsed.scheme == 'http' || parsed.scheme == 'https') &&
      parsed.host.isNotEmpty &&
      !baseUrl.endsWith('/');
}
