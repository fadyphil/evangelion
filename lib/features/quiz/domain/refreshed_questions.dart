import 'package:evangelion/core/domain/entities/question.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'refreshed_questions.freezed.dart';

@freezed
final class RefreshedQuestions with _$RefreshedQuestions {
  const RefreshedQuestions({
    required this.readingId,
    required this.reference,
    required this.pointsEarnedToday,
    required this.questions,
  });

  final String readingId;

  final String reference;

  final int pointsEarnedToday;

  final List<Question> questions;

  int get questionCount => questions.length;

  RefreshedQuestions copyWithReadingId(String readingId) => RefreshedQuestions(
    readingId: readingId,
    reference: reference,
    pointsEarnedToday: pointsEarnedToday,
    questions: questions,
  );
}
