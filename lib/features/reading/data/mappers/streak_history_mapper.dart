import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:fpdart/fpdart.dart';

final class StreakHistoryMapper {
  const StreakHistoryMapper();

  static const String historyEndpoint = '/api/v1/streak';

  Result<List<StreakHistoryEntry>> map(Object? body) {
    if (body is! Map<Object?, Object?>) {
      return Result<List<StreakHistoryEntry>>.left(_notAnObject(body));
    }

    final Object? rawHistory = body['history'];
    if (rawHistory is! List<Object?>) {
      return Result<List<StreakHistoryEntry>>.left(
        _bad('history', rawHistory, 'an array'),
      );
    }

    final List<StreakHistoryEntry> entries = <StreakHistoryEntry>[];
    for (int index = 0; index < rawHistory.length; index++) {
      final Result<StreakHistoryEntry> row = _row(rawHistory[index], index);
      if (row case Left<Failure, StreakHistoryEntry>(value: final failure)) {
        return Result<List<StreakHistoryEntry>>.left(failure);
      }
      entries.add(row.getOrElse((_) => _unreachable));
    }
    return Result<List<StreakHistoryEntry>>.of(
      List<StreakHistoryEntry>.unmodifiable(entries),
    );
  }

  static const StreakHistoryEntry _unreachable = StreakHistoryEntry(
    readingId: '',
    scheduledDate: '',
    bookNumber: 0,
    bookNameEn: '',
    bookNameAr: '',
    referenceEn: '',
    referenceAr: '',
    totalQuestions: 0,
    answeredQuestions: 0,
    correctAnswers: 0,
    pointsEarned: 0,
    isCompleted: false,
  );

  Result<StreakHistoryEntry> _row(Object? raw, int index) {
    if (raw is! Map<Object?, Object?>) {
      return Result<StreakHistoryEntry>.left(
        Failure(
          kind: FailureKind.serialization,
          message:
              'Could not read the streak history: `history[$index]` is '
              '${raw == null ? 'absent' : 'a ${raw.runtimeType}'}, not a JSON '
              'object.',
        ),
      );
    }

    final Result<String> referenceAr = _referenceArm(raw, 'ar', index);
    final Result<String> referenceEn = _referenceArm(raw, 'en', index);

    final Result<String> readingId = _string(raw, 'reading_id', index);
    final Result<String> scheduledDate = _string(raw, 'scheduled_date', index);
    final Result<int> bookNumber = _int(raw, 'book_number', index);
    final Result<String> bookNameEn = _string(raw, 'book_name_en', index);
    final Result<String> bookNameAr = _string(raw, 'book_name_ar', index);
    final Result<int> totalQuestions = _int(raw, 'total_questions', index);
    final Result<int> answeredQuestions = _int(
      raw,
      'answered_questions',
      index,
    );
    final Result<int> correctAnswers = _int(raw, 'correct_answers', index);
    final Result<int> pointsEarned = _int(raw, 'points_earned', index);
    final Result<bool> isCompleted = _bool(raw, 'is_completed', index);

    final Result<void> scalars = _firstFailure(<Result<Object?>>[
      readingId,
      scheduledDate,
      bookNumber,
      bookNameEn,
      bookNameAr,
      referenceAr,
      referenceEn,
      totalQuestions,
      answeredQuestions,
      correctAnswers,
      pointsEarned,
      isCompleted,
    ]);
    if (scalars case Left<Failure, void>(value: final failure)) {
      return Result<StreakHistoryEntry>.left(failure);
    }

    return Result<StreakHistoryEntry>.of(
      StreakHistoryEntry(
        readingId: readingId.getOrElse((_) => ''),
        scheduledDate: scheduledDate.getOrElse((_) => ''),
        bookNumber: bookNumber.getOrElse((_) => 0),
        bookNameEn: bookNameEn.getOrElse((_) => ''),
        bookNameAr: bookNameAr.getOrElse((_) => ''),
        referenceEn: referenceEn.getOrElse((_) => ''),
        referenceAr: referenceAr.getOrElse((_) => ''),
        totalQuestions: totalQuestions.getOrElse((_) => 0),
        answeredQuestions: answeredQuestions.getOrElse((_) => 0),
        correctAnswers: correctAnswers.getOrElse((_) => 0),
        pointsEarned: pointsEarned.getOrElse((_) => 0),
        isCompleted: isCompleted.getOrElse((_) => false),
      ),
    );
  }

  Result<String> _referenceArm(
    Map<Object?, Object?> row,
    String arm,
    int index,
  ) {
    final Object? reference = row['reference'];
    if (reference is! Map<Object?, Object?>) {
      return Result<String>.left(
        Failure(
          kind: FailureKind.serialization,
          message:
              'Could not read the streak history: `history[$index].reference` is '
              '${reference == null ? 'absent' : 'a ${reference.runtimeType}'}, '
              'not a JSON object.',
        ),
      );
    }
    final Object? value = reference[arm];
    return value is String
        ? Result<String>.of(value)
        : Result<String>.left(
            _bad('history[$index].reference.$arm', value, 'a String'),
          );
  }

  Result<String> _string(Map<Object?, Object?> row, String key, int index) {
    final Object? value = row[key];
    return value is String
        ? Result<String>.of(value)
        : Result<String>.left(_bad('history[$index].$key', value, 'a String'));
  }

  Result<int> _int(Map<Object?, Object?> row, String key, int index) {
    final Object? value = row[key];
    return value is int
        ? Result<int>.of(value)
        : Result<int>.left(_bad('history[$index].$key', value, 'an int'));
  }

  Result<bool> _bool(Map<Object?, Object?> row, String key, int index) {
    final Object? value = row[key];
    return value is bool
        ? Result<bool>.of(value)
        : Result<bool>.left(_bad('history[$index].$key', value, 'a bool'));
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
        'Could not read the streak history: the response body was empty. A 200 '
            'with no body is what a proxy returns when it swallows the upstream.',
      final String text when text.trimLeft().startsWith('<') =>
        'Could not read the streak history: the response body is an HTML document '
            '(${text.length} characters), not JSON. Something between the app and '
            'the backend answered instead of it.',
      final Object other =>
        'Could not read the streak history: the response body is a '
            '${other.runtimeType}, not a JSON object.',
    },
  );

  Failure _bad(String key, Object? value, String expected) => Failure(
    kind: FailureKind.serialization,
    message:
        'Could not read the streak history: `$key` is '
        '${value == null ? 'absent' : '$value (${value.runtimeType})'}, '
        'and $expected was expected.',
  );
}
