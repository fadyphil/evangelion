import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/servant/domain/entities/roster_student.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';
import 'package:fpdart/fpdart.dart';

final class ReportMapper {
  const ReportMapper();

  static const String endpoint = '/api/v1/servant/reports/daily';

  static String pathFor({required int groupId, required String date}) =>
      '$endpoint?group_id=$groupId&date=${Uri.encodeQueryComponent(date)}';

  Result<ServantReport> map(Object? body) {
    if (body is! Map<Object?, Object?>) {
      return Result<ServantReport>.left(_notAnObject(body));
    }

    final Result<int> groupId = _int(body, 'group_id');
    final Result<String> reportDate = _string(body, 'report_date');
    final Result<int> totalStudents = _int(body, 'total_students');
    final Result<int> completedCount = _int(body, 'completed_count');
    final Result<List<Object?>> rawStudents = _list(body, 'students');

    final Result<void> gate = _firstFailure(<Result<Object?>>[
      groupId,
      reportDate,
      totalStudents,
      completedCount,
      rawStudents,
    ]);
    if (gate case Left<Failure, void>(value: final failure)) {
      return Result<ServantReport>.left(failure);
    }

    final Result<List<RosterStudent>> students = _students(
      rawStudents.getOrElse((_) => const <Object?>[]),
    );
    if (students case Left<Failure, List<RosterStudent>>(
      value: final failure,
    )) {
      return Result<ServantReport>.left(failure);
    }

    return Result<ServantReport>.of(
      ServantReport(
        groupId: groupId.getOrElse((_) => 0),
        reportDate: reportDate.getOrElse((_) => ''),
        totalStudents: totalStudents.getOrElse((_) => 0),
        completedCount: completedCount.getOrElse((_) => 0),
        students: students.getOrElse((_) => const <RosterStudent>[]),
      ),
    );
  }

  Result<List<RosterStudent>> _students(List<Object?> raw) {
    final List<RosterStudent> students = <RosterStudent>[];
    for (int index = 0; index < raw.length; index++) {
      final Object? entry = raw[index];
      if (entry is! Map<Object?, Object?>) {
        return Result<List<RosterStudent>>.left(
          _bad('students[$index]', entry, 'a JSON object'),
        );
      }
      final Result<RosterStudent> student = _student(entry, index);
      if (student case Left<Failure, RosterStudent>(value: final failure)) {
        return Result<List<RosterStudent>>.left(failure);
      }
      if (student case Right<Failure, RosterStudent>(
        :final RosterStudent value,
      )) {
        students.add(value);
      }
    }
    return Result<List<RosterStudent>>.of(students);
  }

  Result<RosterStudent> _student(Map<Object?, Object?> entry, int index) {
    final String where = 'students[$index]';
    final Result<String> userId = _string(entry, 'user_id', where: where);
    final Result<String> fullName = _string(entry, 'full_name', where: where);
    final Result<String> preferredLang = _string(
      entry,
      'preferred_lang',
      where: where,
    );
    final Result<int> totalPoints = _int(entry, 'total_points', where: where);
    final Result<int> currentStreak = _int(
      entry,
      'current_streak',
      where: where,
    );
    final Result<int> pointsEarnedToday = _int(
      entry,
      'points_earned_today',
      where: where,
    );
    final Result<bool> completedToday = _bool(
      entry,
      'completed_today',
      where: where,
    );
    final Result<String> questionsProgress = _string(
      entry,
      'questions_progress',
      where: where,
    );

    final Result<void> fields = _firstFailure(<Result<Object?>>[
      userId,
      fullName,
      preferredLang,
      totalPoints,
      currentStreak,
      pointsEarnedToday,
      completedToday,
      questionsProgress,
    ]);
    if (fields case Left<Failure, void>(value: final failure)) {
      return Result<RosterStudent>.left(failure);
    }

    return Result<RosterStudent>.of(
      RosterStudent(
        userId: userId.getOrElse((_) => ''),
        fullName: fullName.getOrElse((_) => ''),
        preferredLang: preferredLang.getOrElse((_) => ''),
        totalPoints: totalPoints.getOrElse((_) => 0),
        currentStreak: currentStreak.getOrElse((_) => 0),
        pointsEarnedToday: pointsEarnedToday.getOrElse((_) => 0),
        completedToday: completedToday.getOrElse((_) => false),
        questionsProgress: questionsProgress.getOrElse((_) => ''),
      ),
    );
  }

  Result<String> _string(
    Map<Object?, Object?> body,
    String key, {
    String? where,
  }) {
    final Object? value = body[key];
    return value is String
        ? Result<String>.of(value)
        : Result<String>.left(_bad(_at(key, where), value, 'a String'));
  }

  Result<int> _int(Map<Object?, Object?> body, String key, {String? where}) {
    final Object? value = body[key];
    return value is int
        ? Result<int>.of(value)
        : Result<int>.left(_bad(_at(key, where), value, 'an int'));
  }

  Result<bool> _bool(Map<Object?, Object?> body, String key, {String? where}) {
    final Object? value = body[key];
    return value is bool
        ? Result<bool>.of(value)
        : Result<bool>.left(_bad(_at(key, where), value, 'a bool'));
  }

  Result<List<Object?>> _list(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is List<Object?>
        ? Result<List<Object?>>.of(value)
        : Result<List<Object?>>.left(_bad(key, value, 'a list'));
  }

  static String _at(String key, String? where) =>
      where == null ? key : '$where.$key';

  Result<void> _firstFailure(List<Result<Object?>> results) {
    for (final Result<Object?> result in results) {
      if (result case Left<Failure, Object?>(value: final failure)) {
        return Result<void>.left(failure);
      }
    }
    return const Right<Failure, void>(null);
  }

  Failure _notAnObject(Object? body) => Failure(
    kind: FailureKind.serialization,
    message: switch (body) {
      null =>
        'Could not read the report from $endpoint: the response body was empty. A '
            '200 with no body is what a proxy returns when it swallows the '
            'upstream.',
      final String text when text.trimLeft().startsWith('<') =>
        'Could not read the report from $endpoint: the response body is an HTML '
            'document (${text.length} characters), not JSON. Something between the '
            'app and the backend answered instead of it.',
      final Object other =>
        'Could not read the report from $endpoint: the response body is a '
            '${other.runtimeType}, not a JSON object.',
    },
  );

  Failure _bad(String key, Object? value, String expected) => Failure(
    kind: FailureKind.serialization,
    message:
        'Could not read the report from $endpoint: `$key` is '
        '${value == null ? 'absent' : '$value (${value.runtimeType})'}, '
        'and $expected was expected.',
  );
}
