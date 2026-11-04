import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/servant/domain/entities/commit_result.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:fpdart/fpdart.dart';

final class QuestionMapper {
  const QuestionMapper();

  static const String commitEndpoint = '/api/v1/admin/questions/commit';

  static const String aiGenerateEndpoint =
      '/api/v1/admin/questions/ai-generate';

  static Map<String, Object?> commitBodyFor({
    required String readingId,
    required List<QuestionDraft> questions,
  }) => <String, Object?>{
    'reading_id': readingId,
    'questions': <Map<String, Object?>>[
      for (final QuestionDraft question in questions) _questionBody(question),
    ],
  };

  static Map<String, Object?> _questionBody(QuestionDraft question) {
    final Map<String, Object?> body = <String, Object?>{
      'type': question.type.wireValue,
      'prompt_ar': question.promptAr,
      'prompt_en': question.promptEn,
      'correct_answer': question.correctAnswer,
      'points_value': question.pointsValue,
      'sort_order': question.sortOrder,
      'is_approved': question.isApproved,
    };
    if (question.options.isNotEmpty) {
      body['options'] = <String, Object?>{
        for (final MapEntry<String, QuestionOption> option
            in question.options.entries)
          option.key: <String, Object?>{
            'ar': option.value.ar,
            'en': option.value.en,
          },
      };
    }
    return body;
  }

  static Result<Map<String, Object?>> aiGenerateBodyFor({
    required String readingId,
    required QuestionType type,
  }) {
    if (type == QuestionType.shortAnswer) {
      return Result<Map<String, Object?>>.left(
        const Failure(
          kind: FailureKind.validation,
          message:
              'The AI draft endpoint only generates multiple-choice and '
              'true/false questions, so a short answer cannot be drafted.',
        ),
      );
    }
    return Result<Map<String, Object?>>.of(<String, Object?>{
      'reading_id': readingId,
      'type': type.wireValue,
    });
  }

  Result<CommitResult> mapCommitResult(Object? body) {
    if (body is! Map<Object?, Object?>) {
      return Result<CommitResult>.left(_notAnObject(body));
    }

    final Result<String> message = _string(body, 'message');
    final Result<List<String>> questionIds = _stringList(body, 'question_ids');

    final Result<void> gate = _firstFailure(<Result<Object?>>[
      message,
      questionIds,
    ]);
    if (gate case Left<Failure, void>(value: final failure)) {
      return Result<CommitResult>.left(failure);
    }

    return Result<CommitResult>.of(
      CommitResult(
        message: message.getOrElse((_) => ''),
        questionIds: questionIds.getOrElse((_) => const <String>[]),
      ),
    );
  }

  Result<QuestionDraft> mapDraft(Object? body) {
    if (body is! Map<Object?, Object?>) {
      return Result<QuestionDraft>.left(_notAnObject(body));
    }

    final Object? rawDraft = body['draft_question'];
    if (rawDraft is! Map<Object?, Object?>) {
      return Result<QuestionDraft>.left(
        _bad('draft_question', rawDraft, 'a JSON object'),
      );
    }

    final Result<QuestionType> type = _type(rawDraft, 'type');
    final Result<String> promptAr = _string(rawDraft, 'prompt_ar');
    final Result<String> promptEn = _string(rawDraft, 'prompt_en');
    final Result<String> correctAnswer = _string(rawDraft, 'correct_answer');
    final Result<Map<String, QuestionOption>> options = _options(
      rawDraft,
      'options',
    );

    final Result<void> gate = _firstFailure(<Result<Object?>>[
      type,
      promptAr,
      promptEn,
      correctAnswer,
      options,
    ]);
    if (gate case Left<Failure, void>(value: final failure)) {
      return Result<QuestionDraft>.left(failure);
    }

    return Result<QuestionDraft>.of(
      QuestionDraft(
        type: type.getOrElse((_) => QuestionType.mcq),
        promptAr: promptAr.getOrElse((_) => ''),
        promptEn: promptEn.getOrElse((_) => ''),
        options: options.getOrElse((_) => const <String, QuestionOption>{}),
        correctAnswer: correctAnswer.getOrElse((_) => ''),

        pointsValue: 10,
        sortOrder: 1,
        isApproved: true,
      ),
    );
  }

  Result<String> _string(
    Map<Object?, Object?> body,
    String key, {
    String? path,
  }) {
    final Object? value = body[key];
    return value is String
        ? Result<String>.of(value)
        : Result<String>.left(_bad(path ?? key, value, 'a String'));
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

  Result<QuestionType> _type(Map<Object?, Object?> body, String key) {
    final Object? value = body[key];
    if (value is! String) {
      return Result<QuestionType>.left(_bad(key, value, 'a String'));
    }
    final QuestionType? type = QuestionType.fromWire(value);
    return type == null
        ? Result<QuestionType>.left(
            _bad(key, value, 'one of mcq, true_false, short_answer'),
          )
        : Result<QuestionType>.of(type);
  }

  Result<Map<String, QuestionOption>> _options(
    Map<Object?, Object?> body,
    String key,
  ) {
    final Object? value = body[key];
    if (value == null) {
      return Result<Map<String, QuestionOption>>.left(
        _bad(key, null, 'a JSON object of options'),
      );
    }
    if (value is! Map<Object?, Object?>) {
      return Result<Map<String, QuestionOption>>.left(
        _bad(key, value, 'a JSON object of options'),
      );
    }

    final Map<String, QuestionOption> options = <String, QuestionOption>{};
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      final Object? label = entry.key;
      final Object? option = entry.value;
      if (label is! String) {
        return Result<Map<String, QuestionOption>>.left(
          _bad(key, label, 'a String key'),
        );
      }
      if (option is! Map<Object?, Object?>) {
        return Result<Map<String, QuestionOption>>.left(
          _bad('$key.$label', option, 'a JSON object'),
        );
      }
      final Result<String> ar = _string(option, 'ar', path: '$key.$label.ar');
      final Result<String> en = _string(option, 'en', path: '$key.$label.en');
      if (ar case Left<Failure, String>(value: final failure)) {
        return Result<Map<String, QuestionOption>>.left(failure);
      }
      if (en case Left<Failure, String>(value: final failure)) {
        return Result<Map<String, QuestionOption>>.left(failure);
      }
      options[label] = QuestionOption(
        ar: ar.getOrElse((_) => ''),
        en: en.getOrElse((_) => ''),
      );
    }
    return Result<Map<String, QuestionOption>>.of(options);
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
        'Could not read the question from $commitEndpoint: the response body was '
            'empty. A 200 with no body is what a proxy returns when it swallows '
            'the upstream.',
      final String text when text.trimLeft().startsWith('<') =>
        'Could not read the question from $commitEndpoint: the response body is an '
            'HTML document (${text.length} characters), not JSON. Something '
            'between the app and the backend answered instead of it.',
      final Object other =>
        'Could not read the question from $commitEndpoint: the response body is a '
            '${other.runtimeType}, not a JSON object.',
    },
  );

  Failure _bad(String path, Object? value, String expected) => Failure(
    kind: FailureKind.serialization,
    message:
        'Could not read the question from $commitEndpoint: `$path` is '
        '${value == null ? 'absent' : '$value (${value.runtimeType})'}, '
        'and $expected was expected.',
  );
}
