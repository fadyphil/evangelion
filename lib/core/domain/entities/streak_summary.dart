import 'package:freezed_annotation/freezed_annotation.dart';

part 'streak_summary.freezed.dart';

enum StreakTodayStatus {
  completed('completed'),

  pending('pending'),

  offDay('off_day'),

  broken('broken');

  const StreakTodayStatus(this.code);

  final String code;

  static StreakTodayStatus? fromCode(String code) => switch (code) {
    'completed' => completed,
    'pending' => pending,
    'off_day' => offDay,
    'broken' => broken,
    _ => null,
  };
}

@freezed
final class StreakSummary with _$StreakSummary {
  const StreakSummary({
    required this.currentStreak,
    required this.longestStreak,
    required this.lastCompletedDate,
    required this.todayStatus,
    required this.todayCompleted,
    required this.todayScheduled,
    required this.nextMilestone,
    required this.daysToMilestone,
  });

  final int currentStreak;

  final int longestStreak;

  final String lastCompletedDate;

  final StreakTodayStatus todayStatus;

  final bool todayCompleted;

  final bool todayScheduled;

  final int nextMilestone;

  final int daysToMilestone;
}
