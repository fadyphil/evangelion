import 'package:freezed_annotation/freezed_annotation.dart';

part 'question_draft.freezed.dart';

enum QuestionType {
  mcq('mcq'),

  trueFalse('true_false'),

  shortAnswer('short_answer');

  const QuestionType(this.wireValue);

  final String wireValue;

  static QuestionType? fromWire(String wire) => switch (wire) {
    'mcq' => QuestionType.mcq,
    'true_false' => QuestionType.trueFalse,
    'short_answer' => QuestionType.shortAnswer,
    _ => null,
  };
}

@freezed
final class QuestionOption with _$QuestionOption {
  const QuestionOption({required this.ar, required this.en});

  final String ar;

  final String en;
}

@freezed
final class QuestionDraft with _$QuestionDraft {
  const QuestionDraft({
    required this.type,
    required this.promptAr,
    required this.promptEn,
    required this.options,
    required this.correctAnswer,
    required this.pointsValue,
    required this.sortOrder,
    required this.isApproved,
  });

  final QuestionType type;

  final String promptAr;

  final String promptEn;

  final Map<String, QuestionOption> options;

  final String correctAnswer;

  final int pointsValue;

  final int sortOrder;

  final bool isApproved;
}
