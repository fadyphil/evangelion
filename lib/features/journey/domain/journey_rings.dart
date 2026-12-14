import 'package:evangelion/core/domain/entities/streak_history_entry.dart';

final class JourneyRings {
  const JourneyRings({
    required this.completion,
    required this.answered,
    required this.accuracy,
    required this.answeredShare,
  });

  final double completion;

  final int answered;

  final double accuracy;

  final double answeredShare;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JourneyRings &&
          runtimeType == other.runtimeType &&
          completion == other.completion &&
          answered == other.answered &&
          accuracy == other.accuracy &&
          answeredShare == other.answeredShare;

  @override
  int get hashCode =>
      Object.hash(completion, answered, accuracy, answeredShare);
}

JourneyRings deriveJourneyRings(List<StreakHistoryEntry> history) {
  int completed = 0;
  int answered = 0;
  int correct = 0;
  int total = 0;

  for (final StreakHistoryEntry entry in history) {
    if (entry.isCompleted) {
      completed++;
    }
    answered += entry.answeredQuestions;
    correct += entry.correctAnswers;
    total += entry.totalQuestions;
  }

  final int days = history.length;
  return JourneyRings(
    completion: days == 0 ? 0.0 : completed / days,
    answered: answered,
    accuracy: answered == 0 ? 0.0 : correct / answered,

    answeredShare: total == 0 ? 0.0 : answered / total,
  );
}
