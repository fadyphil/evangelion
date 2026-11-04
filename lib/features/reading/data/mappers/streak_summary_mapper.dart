import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:fpdart/fpdart.dart';

final class StreakSummaryMapper {
  const StreakSummaryMapper();

  static const String summaryEndpoint = '/api/v1/streak/summary';

  Result<StreakSummary> map(Object? body) {
    if (body is! Map<Object?, Object?>) {
      return Result<StreakSummary>.left(_notAnObject(body));
    }

    final Result<int> currentStreak = _int(body, 'current_streak');
    final Result<int> longestStreak = _int(body, 'longest_streak');
    final Result<String> lastCompletedDate = _string(
      body,
      'last_completed_date',
    );
    final Result<StreakTodayStatus> todayStatus = _status(body);
    final Result<bool> todayCompleted = _bool(body, 'today_completed');
    final Result<bool> todayScheduled = _bool(body, 'today_scheduled');
    final Result<int> nextMilestone = _int(body, 'next_milestone');
    final Result<int> daysToMilestone = _int(body, 'days_to_milestone');

    final Result<void> scalars = _firstFailure(<Result<Object?>>[
      currentStreak,
      longestStreak,
      lastCompletedDate,
      todayStatus,
      todayCompleted,
      todayScheduled,
      nextMilestone,
      daysToMilestone,
    ]);
    if (scalars case Left<Failure, void>(value: final failure)) {
      return Result<StreakSummary>.left(failure);
    }

    return Result<StreakSummary>.of(
      StreakSummary(
        currentStreak: currentStreak.getOrElse((_) => 0),
        longestStreak: longestStreak.getOrElse((_) => 0),
        lastCompletedDate: lastCompletedDate.getOrElse((_) => ''),
        todayStatus: todayStatus.getOrElse((_) => StreakTodayStatus.pending),
        todayCompleted: todayCompleted.getOrElse((_) => false),
        todayScheduled: todayScheduled.getOrElse((_) => false),
        nextMilestone: nextMilestone.getOrElse((_) => 0),
        daysToMilestone: daysToMilestone.getOrElse((_) => 0),
      ),
    );
  }

  Result<StreakTodayStatus> _status(Map<Object?, Object?> body) {
    final Object? value = body['today_status'];
    if (value is! String) {
      return Result<StreakTodayStatus>.left(
        _bad('today_status', value, 'a String'),
      );
    }
    final StreakTodayStatus? status = StreakTodayStatus.fromCode(value);
    return status == null
        ? Result<StreakTodayStatus>.left(
            _bad('today_status', value, 'one of ${StreakTodayStatus.values}'),
          )
        : Result<StreakTodayStatus>.of(status);
  }

  Result<String> _string(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is String
        ? Result<String>.of(value)
        : Result<String>.left(_bad(key, value, 'a String'));
  }

  Result<int> _int(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is int
        ? Result<int>.of(value)
        : Result<int>.left(_bad(key, value, 'an int'));
  }

  Result<bool> _bool(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is bool
        ? Result<bool>.of(value)
        : Result<bool>.left(_bad(key, value, 'a bool'));
  }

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
        'Could not read the streak summary: the response body was empty. A 200 '
            'with no body is what a proxy returns when it swallows the upstream.',
      final String text when text.trimLeft().startsWith('<') =>
        'Could not read the streak summary: the response body is an HTML document '
            '(${text.length} characters), not JSON. Something between the app and '
            'the backend answered instead of it.',
      final Object other =>
        'Could not read the streak summary: the response body is a '
            '${other.runtimeType}, not a JSON object.',
    },
  );

  Failure _bad(String key, Object? value, String expected) => Failure(
    kind: FailureKind.serialization,
    message:
        'Could not read the streak summary: `$key` is '
        '${value == null ? 'absent' : '$value (${value.runtimeType})'}, '
        'and $expected was expected.',
  );
}
