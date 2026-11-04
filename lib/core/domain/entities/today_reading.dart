import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'today_reading.freezed.dart';

@freezed
final class TodayReading with _$TodayReading {
  const TodayReading({
    required this.readingId,
    required this.groupId,
    required this.scheduledDate,
    required this.language,
    required this.reference,
    required this.translation,
    required this.verseCount,
    required this.firstVerseText,
    required this.questionCount,
    required this.answeredQuestionCount,
    required this.isFullyCompleted,
    required this.pointsEarnedToday,
    required this.currentStreak,
  });

  final String readingId;

  final int groupId;

  final String scheduledDate;

  final ReadingLanguage language;

  final String reference;

  final String translation;

  final int verseCount;

  final String firstVerseText;

  final int questionCount;

  final int answeredQuestionCount;

  final bool isFullyCompleted;

  final int pointsEarnedToday;

  final int currentStreak;
}
