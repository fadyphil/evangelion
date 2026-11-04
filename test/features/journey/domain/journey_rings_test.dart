import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/features/journey/domain/journey_rings.dart';
import 'package:flutter_test/flutter_test.dart';

StreakHistoryEntry _day({
  required int bookNumber,
  required bool isCompleted,
  required int answered,
  required int correct,
  required int total,
  String date = '2026-10-01',
}) => StreakHistoryEntry(
  readingId: 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
  scheduledDate: date,
  bookNumber: bookNumber,
  bookNameEn: 'Book $bookNumber',
  bookNameAr: 'كتاب $bookNumber',
  referenceEn: 'Book $bookNumber 1:1',
  referenceAr: 'كتاب $bookNumber 1: 1',
  totalQuestions: total,
  answeredQuestions: answered,
  correctAnswers: correct,
  pointsEarned: 0,
  isCompleted: isCompleted,
);

void main() {
  group('deriveJourneyRings', () {
    test('an EMPTY history is three zeroes — never a NaN, never a throw', () {
      final JourneyRings rings = deriveJourneyRings(
        const <StreakHistoryEntry>[],
      );

      expect(rings.completion, 0.0);
      expect(rings.answered, 0);
      expect(rings.accuracy, 0.0);
      expect(rings.answeredShare, 0.0);
      expect(rings.completion.isNaN, isFalse);
      expect(rings.accuracy.isNaN, isFalse);
      expect(rings.answeredShare.isNaN, isFalse);
    });

    test('the three quantities, against a hand-built history', () {
      final List<StreakHistoryEntry> history = <StreakHistoryEntry>[
        _day(
          bookNumber: 43,
          isCompleted: true,
          answered: 4,
          correct: 3,
          total: 4,
          date: '2026-10-04',
        ),
        _day(
          bookNumber: 43,
          isCompleted: false,
          answered: 2,
          correct: 1,
          total: 5,
          date: '2026-10-03',
        ),
        _day(
          bookNumber: 19,
          isCompleted: true,
          answered: 6,
          correct: 6,
          total: 6,
          date: '2026-10-02',
        ),
        _day(
          bookNumber: 19,
          isCompleted: false,
          answered: 0,
          correct: 0,
          total: 3,
          date: '2026-09-30',
        ),
      ];

      final JourneyRings rings = deriveJourneyRings(history);

      expect(rings.completion, 0.5);

      expect(rings.answered, 12);

      expect(rings.accuracy, closeTo(0.8333333333, 1e-9));

      expect(rings.answeredShare, closeTo(0.6666666666, 1e-9));
    });

    test('the count ring\'s arc is a REAL ratio, and it is not the count', () {
      final JourneyRings rings = deriveJourneyRings(<StreakHistoryEntry>[
        _day(
          bookNumber: 43,
          isCompleted: true,
          answered: 4,
          correct: 3,
          total: 4,
          date: '2026-10-04',
        ),
        _day(
          bookNumber: 19,
          isCompleted: false,
          answered: 2,
          correct: 1,
          total: 6,
          date: '2026-10-03',
        ),
      ]);

      expect(rings.answered, 6, reason: 'the count is 4 + 2');
      expect(
        rings.answeredShare,
        closeTo(0.6, 1e-9),
        reason: 'and the share is 6 of the 4 + 6 scheduled',
      );
    });

    test('a history of days with NO questions gives a share of zero', () {
      final JourneyRings rings = deriveJourneyRings(<StreakHistoryEntry>[
        _day(
          bookNumber: 43,
          isCompleted: false,
          answered: 0,
          correct: 0,
          total: 0,
          date: '2026-10-04',
        ),
      ]);

      expect(rings.answered, 0);
      expect(rings.answeredShare, 0.0);
      expect(rings.answeredShare.isNaN, isFalse);
    });

    test('a ONE-DAY history: the only day completed, three of five right', () {
      final JourneyRings rings = deriveJourneyRings(<StreakHistoryEntry>[
        _day(
          bookNumber: 43,
          isCompleted: true,
          answered: 5,
          correct: 3,
          total: 5,
        ),
      ]);

      expect(rings.completion, 1.0);
      expect(rings.answered, 5);
      expect(rings.accuracy, 0.6);
    });

    test('a TIE — one completed day against one that was not — is a half', () {
      final JourneyRings rings = deriveJourneyRings(<StreakHistoryEntry>[
        _day(
          bookNumber: 43,
          isCompleted: true,
          answered: 3,
          correct: 2,
          total: 3,
          date: '2026-10-02',
        ),
        _day(
          bookNumber: 43,
          isCompleted: false,
          answered: 1,
          correct: 0,
          total: 3,
        ),
      ]);

      expect(rings.completion, 0.5);
      expect(rings.answered, 4);
      expect(rings.accuracy, 0.5);
    });

    test('a history with NO completed day still counts the questions', () {
      final JourneyRings rings = deriveJourneyRings(<StreakHistoryEntry>[
        _day(
          bookNumber: 43,
          isCompleted: false,
          answered: 2,
          correct: 1,
          total: 4,
          date: '2026-10-03',
        ),
        _day(
          bookNumber: 19,
          isCompleted: false,
          answered: 1,
          correct: 0,
          total: 3,
          date: '2026-10-02',
        ),
        _day(
          bookNumber: 19,
          isCompleted: false,
          answered: 0,
          correct: 0,
          total: 3,
        ),
      ]);

      expect(rings.completion, 0.0);
      expect(rings.answered, 3);
      expect(rings.accuracy, closeTo(0.3333333333, 1e-9));
    });

    test('the same history derives equal rings', () {
      final List<StreakHistoryEntry> history = <StreakHistoryEntry>[
        _day(
          bookNumber: 43,
          isCompleted: true,
          answered: 4,
          correct: 3,
          total: 4,
          date: '2026-10-02',
        ),
        _day(
          bookNumber: 19,
          isCompleted: false,
          answered: 1,
          correct: 0,
          total: 3,
        ),
      ];

      expect(deriveJourneyRings(history), deriveJourneyRings(history));
    });
  });

  group('the rings are a value, and the value has FOUR fields', () {
    test('two rings that differ only in answeredShare are NOT equal', () {
      const JourneyRings base = JourneyRings(
        completion: 0.5,
        answered: 12,
        accuracy: 0.75,
        answeredShare: 0.4,
      );
      const JourneyRings movedShare = JourneyRings(
        completion: 0.5,
        answered: 12,
        accuracy: 0.75,
        answeredShare: 0.9,
      );

      expect(base.answeredShare, isNot(movedShare.answeredShare));
      expect(base, isNot(movedShare));
      expect(movedShare, isNot(base));
    });

    test('and their hash codes differ', () {
      const JourneyRings base = JourneyRings(
        completion: 0.5,
        answered: 12,
        accuracy: 0.75,
        answeredShare: 0.4,
      );
      const JourneyRings movedShare = JourneyRings(
        completion: 0.5,
        answered: 12,
        accuracy: 0.75,
        answeredShare: 0.9,
      );

      expect(base.hashCode, isNot(movedShare.hashCode));
    });

    test('and rings that agree on all four ARE equal, with one hash', () {
      const JourneyRings a = JourneyRings(
        completion: 0.5,
        answered: 12,
        accuracy: 0.75,
        answeredShare: 0.4,
      );
      const JourneyRings b = JourneyRings(
        completion: 0.5,
        answered: 12,
        accuracy: 0.75,
        answeredShare: 0.4,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });

  group('the zero cases', () {
    test(
      'a history nobody answered divides by zero without dividing by zero',
      () {
        final JourneyRings rings = deriveJourneyRings(<StreakHistoryEntry>[
          _day(
            bookNumber: 43,
            isCompleted: false,
            answered: 0,
            correct: 0,
            total: 3,
            date: '2026-10-02',
          ),
          _day(
            bookNumber: 19,
            isCompleted: false,
            answered: 0,
            correct: 0,
            total: 3,
          ),
        ]);

        expect(rings.answered, 0);
        expect(rings.accuracy, 0.0);
        expect(rings.accuracy.isNaN, isFalse);
        expect(rings.completion, 0.0);
      },
    );

    test('and the empty history is the other zero — zero days of zero', () {
      final JourneyRings rings = deriveJourneyRings(
        const <StreakHistoryEntry>[],
      );

      expect(rings.completion, 0.0);
      expect(rings.completion.isNaN, isFalse);
    });
  });
}
