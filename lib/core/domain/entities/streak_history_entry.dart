import 'package:freezed_annotation/freezed_annotation.dart';

part 'streak_history_entry.freezed.dart';

@freezed
final class StreakHistoryEntry with _$StreakHistoryEntry {
  const StreakHistoryEntry({
    required this.readingId,
    required this.scheduledDate,
    required this.bookNumber,
    required this.bookNameEn,
    required this.bookNameAr,
    required this.referenceEn,
    required this.referenceAr,
    required this.totalQuestions,
    required this.answeredQuestions,
    required this.correctAnswers,
    required this.pointsEarned,
    required this.isCompleted,
  });

  final String readingId;

  final String scheduledDate;

  final int bookNumber;

  final String bookNameEn;

  final String bookNameAr;

  final String referenceEn;

  final String referenceAr;

  final int totalQuestions;

  final int answeredQuestions;

  final int correctAnswers;

  final int pointsEarned;

  final bool isCompleted;
}
