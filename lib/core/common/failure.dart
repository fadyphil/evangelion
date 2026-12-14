enum FailureKind {
  network,

  timeout,

  unauthorized,

  forbidden,

  notFound,

  conflict,

  validation,

  server,

  serialization,

  cancelled,

  storage,

  unknown,
}

final class Failure {
  const Failure({
    required this.kind,
    required this.message,
    this.statusCode,
    this.details,
  });

  final FailureKind kind;

  final String message;

  final int? statusCode;

  final Map<String, Object?>? details;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Failure &&
          runtimeType == other.runtimeType &&
          kind == other.kind &&
          message == other.message &&
          statusCode == other.statusCode;

  @override
  int get hashCode => Object.hash(kind, message, statusCode);

  @override
  String toString() =>
      'Failure(kind: ${kind.name}, statusCode: $statusCode, '
      'message: $message)';
}
