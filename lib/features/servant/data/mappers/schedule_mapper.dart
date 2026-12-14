import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/servant/domain/entities/reading_schedule.dart';
import 'package:evangelion/features/servant/domain/entities/schedule_result.dart';
import 'package:fpdart/fpdart.dart';

final class ScheduleMapper {
  const ScheduleMapper();

  static const String endpoint = '/api/v1/admin/readings/schedule';

  static Map<String, Object?> bodyFor(ReadingSchedule schedule) {
    final Map<String, Object?> body = <String, Object?>{
      'group_ids': <int>[...schedule.groupIds],
      'scheduled_date': schedule.scheduledDate,
      'book_number': schedule.bookNumber,
      'start_chapter': schedule.startChapter,
      'start_verse': schedule.startVerse,
      'end_verse': schedule.endVerse,
      'excluded_verses': <Map<String, Object?>>[
        for (final ExcludedVerse excluded in schedule.excludedVerses)
          <String, Object?>{
            'chapter': excluded.chapter,
            'verse': excluded.verse,
          },
      ],
      'generate_ai_questions': schedule.generateAiQuestions,
    };
    final int? endChapter = schedule.endChapter;
    if (endChapter != null) {
      body['end_chapter'] = endChapter;
    }
    return body;
  }

  Result<ScheduleResult> mapScheduleResult(Object? body) {
    if (body is! Map<Object?, Object?>) {
      return Result<ScheduleResult>.left(_notAnObject(body));
    }

    final Result<String> message = _string(body, 'message');
    final Result<List<String>> readingIds = _stringList(body, 'reading_ids');

    final Result<void> gate = _firstFailure(<Result<Object?>>[
      message,
      readingIds,
    ]);
    if (gate case Left<Failure, void>(value: final failure)) {
      return Result<ScheduleResult>.left(failure);
    }

    return Result<ScheduleResult>.of(
      ScheduleResult(
        message: message.getOrElse((_) => ''),
        readingIds: readingIds.getOrElse((_) => const <String>[]),
      ),
    );
  }

  Result<String> _string(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is String
        ? Result<String>.of(value)
        : Result<String>.left(_bad(key, value, 'a String'));
  }

  Result<List<String>> _stringList(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    if (value is! List<Object?>) {
      return Result<List<String>>.left(_bad(key, value, 'a list of strings'));
    }
    final List<String> strings = <String>[];
    for (int index = 0; index < value.length; index++) {
      final Object? entry = value[index];
      if (entry is! String) {
        return Result<List<String>>.left(
          _bad('$key[$index]', entry, 'a String'),
        );
      }
      strings.add(entry);
    }
    return Result<List<String>>.of(strings);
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
        'Could not read the schedule from $endpoint: the response body was empty. '
            'A 200 with no body is what a proxy returns when it swallows the '
            'upstream.',
      final String text when text.trimLeft().startsWith('<') =>
        'Could not read the schedule from $endpoint: the response body is an HTML '
            'document (${text.length} characters), not JSON. Something between the '
            'app and the backend answered instead of it.',
      final Object other =>
        'Could not read the schedule from $endpoint: the response body is a '
            '${other.runtimeType}, not a JSON object.',
    },
  );

  Failure _bad(String key, Object? value, String expected) => Failure(
    kind: FailureKind.serialization,
    message:
        'Could not read the schedule from $endpoint: `$key` is '
        '${value == null ? 'absent' : '$value (${value.runtimeType})'}, '
        'and $expected was expected.',
  );
}
