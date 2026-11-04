import 'package:evangelion/core/domain/entities/question.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'quiz_session.freezed.dart';

@freezed
final class QuizAnswer with _$QuizAnswer {
  const QuizAnswer({required this.question, this.selectedLetter, this.verdict});

  final Question question;

  final String? selectedLetter;

  final SubmitResult? verdict;

  bool get isChecked => verdict != null;

  bool? get isCorrect => verdict?.isCorrect;

  bool get isOpen => !question.alreadyAnswered && !isChecked;

  bool get isAnswerable =>
      !question.alreadyAnswered && selectedLetter != null && !isChecked;

  QuizAnswer withSelection(String letter) =>
      QuizAnswer(question: question, selectedLetter: letter, verdict: verdict);

  QuizAnswer withVerdict(SubmitResult result) => QuizAnswer(
    question: question,
    selectedLetter: selectedLetter,
    verdict: result,
  );
}

@freezed
final class QuizSession with _$QuizSession {
  const QuizSession({
    required this.readingId,
    required this.reference,
    required this.pointsEarnedToday,
    required this.answers,
  });

  factory QuizSession.fromQuestions({
    required String readingId,
    required String reference,
    required int pointsEarnedToday,
    required List<Question> questions,
  }) => QuizSession(
    readingId: readingId,
    reference: reference,
    pointsEarnedToday: pointsEarnedToday,
    answers: <QuizAnswer>[
      for (final Question question in questions) QuizAnswer(question: question),
    ],
  );

  final String readingId;

  final String reference;

  final int pointsEarnedToday;

  final List<QuizAnswer> answers;

  int get questionCount => answers.length;

  int get answeredCount => answers
      .where(
        (QuizAnswer answer) =>
            answer.isChecked || answer.question.alreadyAnswered,
      )
      .length;

  int get runningScore {
    final int earned = answers.fold<int>(0, (int sum, QuizAnswer answer) {
      final SubmitResult? verdict = answer.verdict;
      if (verdict == null || !verdict.isCorrect) return sum;
      return sum + verdict.pointsEarned;
    });
    return pointsEarnedToday + earned;
  }

  bool get isEmpty => answers.isEmpty;

  QuizAnswer? answerAt(int index) =>
      index < 0 || index >= answers.length ? null : answers[index];

  QuizSession withAnswerAt(int index, QuizAnswer answer) {
    if (index < 0 || index >= answers.length) return this;
    return QuizSession(
      readingId: readingId,
      reference: reference,
      pointsEarnedToday: pointsEarnedToday,
      answers: <QuizAnswer>[
        for (int i = 0; i < answers.length; i++)
          if (i == index) answer else answers[i],
      ],
    );
  }

  QuizSession withQuestions({
    required String readingId,
    required String reference,
    required List<Question> questions,
  }) {
    final Map<String, QuizAnswer> previous = <String, QuizAnswer>{
      for (final QuizAnswer answer in answers) answer.question.id: answer,
    };
    return QuizSession(
      readingId: readingId,
      reference: reference,
      pointsEarnedToday: pointsEarnedToday,
      answers: <QuizAnswer>[
        for (final Question question in questions)
          switch (previous[question.id]) {
            final QuizAnswer answer => QuizAnswer(
              question: question,
              selectedLetter: answer.selectedLetter,
              verdict: answer.verdict,
            ),
            null => QuizAnswer(question: question),
          },
      ],
    );
  }
}
