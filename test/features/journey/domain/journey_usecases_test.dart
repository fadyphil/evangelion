import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/features/journey/domain/usecases/get_journey_reader_session.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_history.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_summary.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockStreakRepository extends Mock implements StreakRepository {}

const StreakHistoryEntry _oneDay = StreakHistoryEntry(
  readingId: 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
  scheduledDate: '2026-10-03',
  bookNumber: 43,
  bookNameEn: 'John',
  bookNameAr: 'يوحنا',
  referenceEn: 'John 3:1-5',
  referenceAr: 'يوحنا 3: 1-5',
  totalQuestions: 1,
  answeredQuestions: 1,
  correctAnswers: 1,
  pointsEarned: 0,
  isCompleted: true,
);

void main() {
  setUpAll(() => registerFallbackValue(UserRole.kid));

  late _MockAuthRepository auth;
  late _MockStreakRepository streaks;

  final AuthSession session = AuthSession(
    userId: '11111111-1111-1111-1111-111111111111',
    email: 'david@example.test',
    displayName: 'David Mina',
    initials: 'DM',
    createdAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );

  const StreakSummary summary = StreakSummary(
    currentStreak: 12,
    longestStreak: 30,
    lastCompletedDate: '2026-10-03',
    todayStatus: StreakTodayStatus.completed,
    todayCompleted: true,
    todayScheduled: true,
    nextMilestone: 14,
    daysToMilestone: 2,
  );

  const List<StreakHistoryEntry> history = <StreakHistoryEntry>[_oneDay];

  setUp(() {
    auth = _MockAuthRepository();
    streaks = _MockStreakRepository();

    when(auth.getCurrentSession)
        .thenAnswer((_) async => Right<Failure, AuthSession>(session));
    when(streaks.summary)
        .thenAnswer((_) async => const Right<Failure, StreakSummary>(summary));
    when(streaks.history).thenAnswer(
      (_) async => const Right<Failure, List<StreakHistoryEntry>>(history),
    );
  });

  group('GetJourneyReaderSession', () {
    test('returns the session the port answered', () async {
      expect(
        await GetJourneyReaderSession(auth)(),
        Right<Failure, AuthSession>(session),
      );
    });

    test('and "no session" stays the port\'s failure', () async {
      const Failure noSession = Failure(
        kind: FailureKind.unauthorized,
        message: 'Not signed in.',
      );
      when(auth.getCurrentSession)
          .thenAnswer((_) async => const Left<Failure, AuthSession>(noSession));

      expect(
        await GetJourneyReaderSession(auth)(),
        const Left<Failure, AuthSession>(noSession),
      );
    });

    test('and it asks for the *current* session, not a sign-in', () async {
      await GetJourneyReaderSession(auth)();

      verify(auth.getCurrentSession).called(1);
      verifyNever(
        () => auth.signIn(
          email: any(named: 'email'),
          password: any(named: 'password'),
          role: any(named: 'role'),
        ),
      );
    });
  });

  group('LoadJourneyStreakSummary', () {
    test('returns what the port answered', () async {
      expect(
        await LoadJourneyStreakSummary(streaks)(),
        const Right<Failure, StreakSummary>(summary),
      );
    });

    test('and a failure is the port\'s failure, unwrapped', () async {
      const Failure failure = Failure(
        kind: FailureKind.network,
        message: 'Could not reach the server.',
      );
      when(streaks.summary)
          .thenAnswer((_) async => const Left<Failure, StreakSummary>(failure));

      expect(
        await LoadJourneyStreakSummary(streaks)(),
        const Left<Failure, StreakSummary>(failure),
      );
    });

    test('and it asks for the SUMMARY, not the history', () async {
      await LoadJourneyStreakSummary(streaks)();

      verify(streaks.summary).called(1);
      verifyNever(streaks.history);
    });

    test('and it is a NoParamsUseCase, not a UseCase<void, _>', () async {
      final Future<Result<StreakSummary>> Function() call =
          LoadJourneyStreakSummary(streaks).call;
      expect(await call(), isA<Result<StreakSummary>>());
    });
  });

  group('LoadJourneyStreakHistory', () {
    test('returns the rows the port answered, in the port\'s order', () async {
      final Result<List<StreakHistoryEntry>> result =
          await LoadJourneyStreakHistory(streaks)();

      expect(result.isRight(), isTrue);
      expect(
        (result as Right<Failure, List<StreakHistoryEntry>>).value,
        equals(history),
      );
    });

    test('and a failure is the port\'s failure, unwrapped', () async {
      const Failure failure = Failure(
        kind: FailureKind.serialization,
        message: 'Could not read the streak history: `history` is absent',
      );
      when(streaks.history).thenAnswer(
        (_) async => const Left<Failure, List<StreakHistoryEntry>>(failure),
      );

      expect(
        await LoadJourneyStreakHistory(streaks)(),
        const Left<Failure, List<StreakHistoryEntry>>(failure),
      );
    });

    test('and it asks for the HISTORY, not the summary', () async {
      await LoadJourneyStreakHistory(streaks)();

      verify(streaks.history).called(1);
      verifyNever(streaks.summary);
    });
  });
}
