import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/features/reading/data/mappers/today_reading_mapper.dart';
import 'package:fpdart/fpdart.dart';

final class SubmitResultMapper {
  const SubmitResultMapper();

  static const String endpoint = '/api/v1/readings/:id/submit';

  static String submitPathFor(String readingId) =>
      '${TodayReadingMapper.readingsRoot}/$readingId/submit';

  Result<SubmitResult> map(Object? body) {
    if (body is! Map<Object?, Object?>) {
      return Result<SubmitResult>.left(_notAnObject(body));
    }

    final Result<String> questionId = _string(body, 'question_id');
    final Result<bool> isCorrect = _bool(body, 'is_correct');
    final Result<int> pointsEarned = _count(body, 'points_earned');
    final Result<int> currentTotalPoints = _count(body, 'current_total_points');
    final Result<int> currentStreak = _streak(body, 'current_streak');
    final Result<int> longestStreak = _count(body, 'longest_streak');
    final Result<bool> readingCompleted = _bool(body, 'reading_completed');

    final Result<void> gate = _firstFailure(<Result<Object?>>[
      questionId,
      isCorrect,
      pointsEarned,
      currentTotalPoints,
      currentStreak,
      longestStreak,
      readingCompleted,
    ]);
    if (gate case Left<Failure, void>(value: final failure)) {
      return Result<SubmitResult>.left(failure);
    }

    return Result<SubmitResult>.of(
      SubmitResult(
        questionId: questionId.getOrElse((_) => ''),
        isCorrect: isCorrect.getOrElse((_) => false),
        pointsEarned: pointsEarned.getOrElse((_) => 0),
        currentTotalPoints: currentTotalPoints.getOrElse((_) => 0),
        currentStreak: currentStreak.getOrElse((_) => 0),
        longestStreak: longestStreak.getOrElse((_) => 0),
        readingCompleted: readingCompleted.getOrElse((_) => false),
      ),
    );
  }

  Result<String> _string(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is String
        ? Result<String>.of(value)
        : Result<String>.left(_bad(key, value, 'a String'));
  }

  Result<bool> _bool(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is bool
        ? Result<bool>.of(value)
        : Result<bool>.left(_bad(key, value, 'a bool'));
  }

  Result<int> _count(Map<Object?, Object?> body, String key) =>
      _nonNegative(body, key, 'a score of 0 or more');

  Result<int> _streak(Map<Object?, Object?> body, String key) =>
      _nonNegative(body, key, 'a count of completed days of 0 or more');

  Result<int> _nonNegative(
    Map<Object?, Object?> body,
    String key,
    String expected,
  ) {
    final Object? value = body[key];
    if (value is! int) {
      return Result<int>.left(_bad(key, value, 'an int'));
    }
    if (value < 0) {
      return Result<int>.left(_bad(key, value, expected));
    }
    return Result<int>.of(value);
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
        'Could not read the answer from $endpoint: the response body was empty. A 200 with no '
            'body is what a proxy returns when it swallows the upstream.',
      final String text when text.trimLeft().startsWith('<') =>
        'Could not read the answer from $endpoint: the response body is an HTML '
            'document '
            '(${text.length} characters), not JSON. Something between the app and '
            'the backend answered instead of it.',
      final Object other =>
        'Could not read the answer from $endpoint: the response body is a '
            '${other.runtimeType}, not a JSON object.',
    },
  );

  Failure _bad(String key, Object? value, String expected) => Failure(
    kind: FailureKind.serialization,
    message:
        'Could not read the answer from $endpoint: `$key` is '
        '${value == null ? 'absent' : '$value (${value.runtimeType})'}, '
        'and $expected was expected.',
  );
}
