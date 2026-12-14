import 'package:evangelion/core/domain/entities/quiz_session.dart';
import 'package:evangelion/core/domain/entities/ritual_haptic.dart';

RitualHaptic? answerHapticFor(QuizAnswer? answer) {
  if (answer == null || !answer.isChecked) return null;
  return answer.isCorrect == true
      ? RitualHaptic.answerCorrect
      : RitualHaptic.answerWrong;
}
