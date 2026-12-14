import 'package:freezed_annotation/freezed_annotation.dart';

part 'roster_student.freezed.dart';

@freezed
final class RosterStudent with _$RosterStudent {
  const RosterStudent({
    required this.userId,
    required this.fullName,
    required this.preferredLang,
    required this.totalPoints,
    required this.currentStreak,
    required this.pointsEarnedToday,
    required this.completedToday,
    required this.questionsProgress,
  });

  final String userId;

  final String fullName;

  final String preferredLang;

  final int totalPoints;

  final int currentStreak;

  final int pointsEarnedToday;

  final bool completedToday;

  final String questionsProgress;

  @override
  String toString() =>
      'RosterStudent(preferredLang: $preferredLang, totalPoints: $totalPoints, '
      'currentStreak: $currentStreak, pointsEarnedToday: $pointsEarnedToday, '
      'completedToday: $completedToday, questionsProgress: $questionsProgress)';
}
