import 'package:freezed_annotation/freezed_annotation.dart';

part 'submit_result.freezed.dart';

@freezed
final class SubmitResult with _$SubmitResult {
  const SubmitResult({
    required this.questionId,
    required this.isCorrect,
    required this.pointsEarned,
    required this.currentTotalPoints,
    required this.currentStreak,
    required this.longestStreak,
    required this.readingCompleted,
  });

  final String questionId;

  final bool isCorrect;

  final int pointsEarned;

  final int currentTotalPoints;

  final int currentStreak;

  final int longestStreak;

  final bool readingCompleted;
}
