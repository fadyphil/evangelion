import 'package:evangelion/core/domain/entities/question.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'scripture_verse.freezed.dart';

String verseDisplayText({required String text, required String? textClean}) =>
    textClean != null && textClean.isNotEmpty ? textClean : text;

@freezed
final class Verse with _$Verse {
  const Verse({
    required this.bookNumber,
    required this.chapter,
    required this.number,
    required this.text,
    this.textClean,
  });

  final int bookNumber;

  final int chapter;

  final int number;

  final String text;

  final String? textClean;

  String get displayText => verseDisplayText(text: text, textClean: textClean);
}

@freezed
final class ScriptureText with _$ScriptureText {
  const ScriptureText({
    required this.readingId,
    required this.groupId,
    required this.scheduledDate,
    required this.language,
    required this.reference,
    required this.translation,
    required this.verses,
    required this.questions,
    required this.isFullyCompleted,
    required this.pointsEarnedToday,
    required this.currentStreak,
    this.isStale = false,
  });

  final String readingId;

  final int groupId;

  final String scheduledDate;

  final ReadingLanguage language;

  final String reference;

  final String translation;

  final List<Verse> verses;

  final List<Question> questions;

  final bool isFullyCompleted;

  final int pointsEarnedToday;

  final int currentStreak;

  /// Whether this passage was **served from yesterday's persisted copy**
  /// because fetching today's failed — the offline-past-midnight case.
  ///
  /// Not persisted: it is derived at serve time from the stored fetch time
  /// (`CachedReadingRepository`), so a stored passage always reads `false`
  /// and only the copy handed to a caller past midnight says otherwise.
  /// The reading screen turns it into its stale notice.
  final bool isStale;

  int get verseCount => verses.length;

  int get questionCount => questions.length;

  int get answeredQuestionCount =>
      questions.where((Question question) => question.alreadyAnswered).length;

  String get firstVerseText => verses.isEmpty ? '' : verses.first.displayText;

  TodayReading toTodayReading() => TodayReading(
    readingId: readingId,
    groupId: groupId,
    scheduledDate: scheduledDate,
    language: language,
    reference: reference,
    translation: translation,
    verseCount: verseCount,
    firstVerseText: firstVerseText,
    questionCount: questionCount,
    answeredQuestionCount: answeredQuestionCount,
    isFullyCompleted: isFullyCompleted,
    pointsEarnedToday: pointsEarnedToday,
    currentStreak: currentStreak,
  );
}
