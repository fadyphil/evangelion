import 'package:dio/dio.dart';
import 'package:evangelion/core/common/failure.dart';

final class ApiErrorMapper {
  const ApiErrorMapper();

  Failure fromDioException(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => _transport(
      FailureKind.timeout,
      _timeoutMessage,
    ),
    DioExceptionType.connectionError || DioExceptionType.badCertificate =>
      _transport(FailureKind.network, _networkMessage),
    DioExceptionType.cancel => _transport(
      FailureKind.cancelled,
      _cancelledMessage,
    ),
    DioExceptionType.unknown => _transport(
      FailureKind.unknown,
      _unknownMessage,
    ),
    DioExceptionType.badResponse => _fromResponse(error.response),
  };

  Failure _fromResponse(Response<Object?>? response) {
    final int? status = response?.statusCode;
    if (status == null || !isHttpStatus(status)) {
      return _transport(FailureKind.unknown, _unknownMessage);
    }

    final DecodedError? decoded = _decode(response?.data);
    return Failure(
      kind: kindForStatus(status),

      message: decoded?.message ?? 'HTTP $status',
      statusCode: status,
      details: decoded?.details,
    );
  }

  Failure _transport(FailureKind kind, String message) =>
      Failure(kind: kind, message: message);

  DecodedError? _decode(Object? body) {
    if (body is! Map) {
      return null;
    }

    final Object? rawMessage = body['message'];
    final String? message = switch (rawMessage) {
      final String text when text.trim().isNotEmpty => text,
      _ => null,
    };

    final bool isDefensiveShape = body.containsKey('statusCode');

    return DecodedError(
      message: message,
      details: isDefensiveShape ? _stringKeyed(body) : null,
    );
  }

  Map<String, Object?> _stringKeyed(Map<Object?, Object?> body) {
    final Map<String, Object?> result = <String, Object?>{};
    for (final MapEntry<Object?, Object?> entry in body.entries) {
      final Object? key = entry.key;
      if (key is String) {
        result[key] = entry.value;
      }
    }
    return result;
  }
}

bool isHttpStatus(int status) => status >= 100 && status <= 599;

FailureKind kindForStatus(int status) {
  if (status >= 500 && isHttpStatus(status)) {
    return FailureKind.server;
  }
  return switch (status) {
    400 || 415 || 422 => FailureKind.validation,
    401 => FailureKind.unauthorized,
    403 => FailureKind.forbidden,
    404 => FailureKind.notFound,
    409 => FailureKind.conflict,
    _ => FailureKind.unknown,
  };
}

final class DecodedError {

  const DecodedError({required this.message, required this.details});
  final String? message;

  final Map<String, Object?>? details;
}

const String _timeoutMessage = 'The request timed out.';
const String _networkMessage = 'Could not reach the server.';
const String _cancelledMessage = 'The request was cancelled.';
const String _unknownMessage = 'Something went wrong.';
