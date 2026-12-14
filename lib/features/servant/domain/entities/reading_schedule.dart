import 'package:freezed_annotation/freezed_annotation.dart';

part 'reading_schedule.freezed.dart';

@freezed
final class ExcludedVerse with _$ExcludedVerse {
  const ExcludedVerse({required this.chapter, required this.verse});

  final int chapter;

  final int verse;
}

@freezed
final class ReadingSchedule with _$ReadingSchedule {
  const ReadingSchedule({
    required this.groupIds,
    required this.scheduledDate,
    required this.bookNumber,
    required this.startChapter,
    required this.startVerse,
    required this.endVerse,
    this.endChapter,
    this.excludedVerses = const <ExcludedVerse>[],
    this.generateAiQuestions = false,
  });

  final List<int> groupIds;

  final String scheduledDate;

  final int bookNumber;

  final int startChapter;

  final int startVerse;

  final int? endChapter;

  final int endVerse;

  final List<ExcludedVerse> excludedVerses;

  final bool generateAiQuestions;
}
