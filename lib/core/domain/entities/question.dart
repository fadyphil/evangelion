import 'package:freezed_annotation/freezed_annotation.dart';

part 'question.freezed.dart';

@freezed
final class Question with _$Question {
  const Question({
    required this.id,
    required this.sortOrder,
    required this.type,
    required this.prompt,
    required this.options,
    required this.pointsValue,
    required this.alreadyAnswered,
    this.userAnswer,
    this.isCorrect,
  });

  final String id;

  final int sortOrder;

  final String type;

  final String prompt;

  final Map<String, String> options;

  final int pointsValue;

  final bool alreadyAnswered;

  final String? userAnswer;

  final bool? isCorrect;
}
