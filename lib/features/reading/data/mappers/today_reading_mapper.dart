import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/question.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/renderable_text.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:fpdart/fpdart.dart';

final class TodayReadingMapper {
  const TodayReadingMapper();

  static const String readingsRoot = '/api/v1/readings';

  static const String todayEndpoint = '$readingsRoot/today';

  static String pathFor(ReadingLanguage language) =>
      '$todayEndpoint/${language.code}';

  Result<ScriptureText> mapScripture(Object? body) {
    if (body is! Map<Object?, Object?>) {
      return Result<ScriptureText>.left(_notAnObject(body));
    }

    final Result<String> readingId = _string(body, 'reading_id');
    final Result<int> groupId = _int(body, 'group_id');
    final Result<String> scheduledDate = _string(body, 'scheduled_date');
    final Result<String> reference = _string(body, 'reference');
    final Result<String> translation = _string(body, 'translation');
    final Result<bool> isFullyCompleted = _bool(body, 'is_fully_completed');
    final Result<int> points = _int(body, 'total_points_earned_today');
    final Result<int> streak = _nonNegativeInt(body, 'current_streak');

    final Result<ReadingLanguage> language = _language(body);

    final Result<List<Object?>> verses = _list(body, 'verses');
    final Result<List<Object?>> questions = _list(body, 'questions');

    final Result<void> scalars = _firstFailure(<Result<Object?>>[
      readingId,
      groupId,
      scheduledDate,
      reference,
      translation,
      isFullyCompleted,
      points,
      streak,
      language,
      verses,
      questions,
    ]);
    if (scalars case Left<Failure, void>(value: final failure)) {
      return Result<ScriptureText>.left(failure);
    }

    final Result<List<Verse>> mappedVerses = _verses(
      verses.getOrElse((_) => <Object?>[]),
    );
    if (mappedVerses case Left<Failure, List<Verse>>(value: final failure)) {
      return Result<ScriptureText>.left(failure);
    }

    final List<Question> mappedQuestions = _questions(
      questions.getOrElse((_) => <Object?>[]),
    );

    return Result<ScriptureText>.of(
      ScriptureText(
        readingId: readingId.getOrElse((_) => ''),
        groupId: groupId.getOrElse((_) => 0),
        scheduledDate: scheduledDate.getOrElse((_) => ''),
        language: language.getOrElse((_) => ReadingLanguage.english),

        reference: renderableTextOrEmpty(reference.getOrElse((_) => '')),
        translation: renderableTextOrEmpty(translation.getOrElse((_) => '')),
        verses: mappedVerses.getOrElse((_) => <Verse>[]),
        questions: mappedQuestions,
        isFullyCompleted: isFullyCompleted.getOrElse((_) => false),
        pointsEarnedToday: points.getOrElse((_) => 0),

        currentStreak: streak.getOrElse((_) => 0),
      ),
    );
  }

  Result<List<Verse>> _verses(List<Object?> raw) {
    if (raw.isEmpty) {
      return Result<List<Verse>>.left(_bad('verses', raw, 'a non-empty list'));
    }

    final List<Verse> mapped = <Verse>[];
    for (int index = 0; index < raw.length; index++) {
      switch (_verseEntry(raw[index], index)) {
        case Right<Failure, Verse>(:final Verse value):
          mapped.add(value);
        case Left<Failure, Verse>(value: final failure):
          if (index == 0) return Result<List<Verse>>.left(failure);
      }
    }

    return Result<List<Verse>>.of(mapped);
  }

  Result<Verse> _verseEntry(Object? entry, int index) {
    if (entry is! Map<Object?, Object?>) {
      return Result<Verse>.left(_bad('verses[$index]', entry, 'an object'));
    }

    return _verse(entry, index);
  }

  Result<Verse> _verse(Map<Object?, Object?> body, int index) {
    final Result<int> bookNumber = _int(body, 'book_number');
    final Result<int> chapter = _int(body, 'chapter');
    final Result<int> number = _int(body, 'verse');
    final Result<String> text = _string(body, 'text');

    final Result<void> gate = _firstFailure(<Result<Object?>>[
      bookNumber,
      chapter,
      number,
      text,
    ]);
    if (gate case Left<Failure, void>(value: final failure)) {
      return Result<Verse>.left(_renamed(failure, 'verses[$index]'));
    }

    final String verseText = text.getOrElse((_) => '');

    if (!isRenderableText(verseText)) {
      return Result<Verse>.left(
        _renamed(
          _bad('text', verseText, _renderableExpectation),
          'verses[$index]',
        ),
      );
    }

    final Object? clean = body['text_clean'];

    return Result<Verse>.of(
      Verse(
        bookNumber: bookNumber.getOrElse((_) => 0),
        chapter: chapter.getOrElse((_) => 0),
        number: number.getOrElse((_) => 0),
        text: verseText,
        textClean: clean is String && isRenderableText(clean) ? clean : null,
      ),
    );
  }

  List<Question> _questions(List<Object?> raw) {
    final List<Question> mapped = <Question>[];
    for (final Object? entry in raw) {
      if (entry is! Map<Object?, Object?>) continue;
      final Result<Question> question = _question(entry);
      if (question case Right<Failure, Question>(:final Question value)) {
        mapped.add(value);
      }
    }
    return mapped;
  }

  Result<Question> _question(Map<Object?, Object?> body) {
    final Result<String> id = _string(body, 'id');
    final Result<int> sortOrder = _int(body, 'sort_order');
    final Result<String> type = _string(body, 'type');
    final Result<String> prompt = _string(body, 'prompt');
    final Result<Map<String, String>> options = _options(body);
    final Result<int> pointsValue = _int(body, 'points_value');

    final Result<void> gate = _firstFailure(<Result<Object?>>[
      id,
      sortOrder,
      type,
      prompt,
      options,
      pointsValue,
    ]);
    if (gate case Left<Failure, void>(value: final failure)) {
      return Result<Question>.left(failure);
    }

    final String questionPrompt = prompt.getOrElse((_) => '');

    if (!isRenderableText(questionPrompt)) {
      return Result<Question>.left(
        _bad('prompt', questionPrompt, _renderableExpectation),
      );
    }

    final Object? answered = body['already_answered'];
    final Object? answer = body['user_answer'];
    final Object? correct = body['is_correct'];

    return Result<Question>.of(
      Question(
        id: id.getOrElse((_) => ''),
        sortOrder: sortOrder.getOrElse((_) => 0),
        type: type.getOrElse((_) => ''),
        prompt: questionPrompt,
        options: options.getOrElse((_) => const <String, String>{}),
        pointsValue: pointsValue.getOrElse((_) => 0),
        alreadyAnswered: answered == true,
        userAnswer: answer is String ? answer : null,
        isCorrect: correct is bool ? correct : null,
      ),
    );
  }

  Result<Map<String, String>> _options(Map<Object?, Object?> body) {
    final Object? value = body['options'];
    if (value is! Map<Object?, Object?>) {
      return Result<Map<String, String>>.left(
        _bad('options', value, 'an object of String to String'),
      );
    }
    final Map<String, String> mapped = <String, String>{};
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      final Object? key = entry.key;
      final Object? option = entry.value;
      if (key is! String || option is! String) {
        return Result<Map<String, String>>.left(
          _bad('options', value, 'an object of String to String'),
        );
      }

      if (!isRenderableText(option)) {
        return Result<Map<String, String>>.left(
          _bad('options.$key', option, _renderableExpectation),
        );
      }
      mapped[key] = option;
    }
    return Result<Map<String, String>>.of(mapped);
  }

  Result<TodayReading> map(Object? body) =>
      mapScripture(body)
          .map((ScriptureText scripture) => scripture.toTodayReading());

  Failure _renamed(Failure failure, String prefix) {
    const String open = '`';
    final int start = failure.message.indexOf(open);
    if (start < 0) return failure;
    final int end = failure.message.indexOf(open, start + 1);
    if (end < 0) return failure;
    return Failure(
      kind: failure.kind,
      message: failure.message.replaceRange(
        start,
        end + 1,
        '$open$prefix.${failure.message.substring(start + 1, end)}$open',
      ),
    );
  }

  Result<ReadingLanguage> _language(Map<Object?, Object?> body) {
    final Object? value = body['language'];
    final ReadingLanguage? language = value is String
        ? ReadingLanguage.fromCode(value)
        : null;
    return language == null
        ? Result<ReadingLanguage>.left(
            _bad('language', value, 'one of ${ReadingLanguage.values}'),
          )
        : Result<ReadingLanguage>.of(language);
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

  Result<int> _nonNegativeInt(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    if (value is! int) {
      return Result<int>.left(_bad(key, value, 'an int'));
    }
    if (value < 0) {
      return Result<int>.left(
        _bad(key, value, 'an int of 0 or more — a count of completed days'),
      );
    }
    return Result<int>.of(value);
  }

  Result<bool> _bool(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is bool
        ? Result<bool>.of(value)
        : Result<bool>.left(_bad(key, value, 'a bool'));
  }

  Result<List<Object?>> _list(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    return value is List<Object?>
        ? Result<List<Object?>>.of(value)
        : Result<List<Object?>>.left(_bad(key, value, 'a list'));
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
        "Could not read today's reading: the response body was empty. A 200 with "
            'no body is what a proxy returns when it swallows the upstream.',
      final String text when text.trimLeft().startsWith('<') =>
        "Could not read today's reading: the response body is an HTML document "
            '(${text.length} characters), not JSON. Something between the app and '
            'the backend answered instead of it.',
      final Object other =>
        "Could not read today's reading: the response body is a "
            '${other.runtimeType}, not a JSON object.',
    },
  );

  Failure _bad(String key, Object? value, String expected) => Failure(
    kind: FailureKind.serialization,
    message:
        "Could not read today's reading: `$key` is "
        '${value == null ? 'absent' : '$value (${value.runtimeType})'}, '
        'and $expected was expected.',
  );

  static const String _renderableExpectation =
      'a String that can be rendered (well-formed UTF-16)';
}
