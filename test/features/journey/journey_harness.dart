library;

import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/router/app_router.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/domain/repositories/auth_repository.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/features/home/presentation/pages/home_page.dart';
import 'package:evangelion/features/journey/data/datasources/medal_local_data_source.dart';
import 'package:evangelion/features/journey/data/repositories/medal_repository_impl.dart';
import 'package:evangelion/features/journey/domain/medal_repository.dart';
import 'package:evangelion/features/journey/domain/usecases/get_journey_reader_session.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_history.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_summary.dart';
import 'package:evangelion/features/journey/presentation/bloc/journey_cubit.dart';
import 'package:evangelion/features/journey/presentation/pages/journey_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import '../../support/app_harness.dart';
import '../../support/design_system_harness.dart';

final AuthSession journeySession = AuthSession(
  userId: '11111111-1111-1111-1111-111111111111',
  displayName: 'Ana Silva',
  email: 'ana@example.com',
  initials: 'AS',
  createdAt: DateTime.utc(2026, 10, 18),
);

const List<StreakHistoryEntry> journeyHistory = <StreakHistoryEntry>[
  StreakHistoryEntry(
    readingId: 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
    scheduledDate: '2026-10-18',
    bookNumber: 43,
    bookNameEn: 'John',
    bookNameAr: 'يوحنا',
    referenceEn: 'John 3:1-5',
    referenceAr: 'يوحنا 3: 1-5',
    totalQuestions: 10,
    answeredQuestions: 10,
    correctAnswers: 9,
    pointsEarned: 100,
    isCompleted: true,
  ),
  StreakHistoryEntry(
    readingId: 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb',
    scheduledDate: '2026-10-17',
    bookNumber: 43,
    bookNameEn: 'John',
    bookNameAr: 'يوحنا',
    referenceEn: 'John 2:1-11',
    referenceAr: 'يوحنا 2: 1-11',
    totalQuestions: 10,
    answeredQuestions: 10,
    correctAnswers: 8,
    pointsEarned: 80,
    isCompleted: true,
  ),
  StreakHistoryEntry(
    readingId: 'cccccccc-cccc-cccc-cccc-cccccccccccc',
    scheduledDate: '2026-10-16',
    bookNumber: 19,
    bookNameEn: 'Psalms',
    bookNameAr: 'المزمور',
    referenceEn: 'Psalms 23:1-6',
    referenceAr: 'المزمور 23: 1-6',
    totalQuestions: 6,
    answeredQuestions: 3,
    correctAnswers: 3,
    pointsEarned: 30,
    isCompleted: false,
  ),
  StreakHistoryEntry(
    readingId: 'dddddddd-dddd-dddd-dddd-dddddddddddd',
    scheduledDate: '2026-10-15',
    bookNumber: 23,
    bookNameEn: 'Proverbs',
    bookNameAr: 'أمثال',
    referenceEn: 'Proverbs 3:1-12',
    referenceAr: 'أمثال 3: 1-12',
    totalQuestions: 4,
    answeredQuestions: 2,
    correctAnswers: 1,
    pointsEarned: 10,
    isCompleted: false,
  ),
];

const StreakSummary journeySummary = StreakSummary(
  currentStreak: 41,
  longestStreak: 44,
  lastCompletedDate: '2026-10-18',
  todayStatus: StreakTodayStatus.completed,
  todayCompleted: true,
  todayScheduled: true,
  nextMilestone: 50,
  daysToMilestone: 9,
);

const int journeyStarsLit = 17;

const Failure journeyFailure = Failure(
  kind: FailureKind.network,
  message: 'Could not reach the server.',
);

final class JourneyAuthRepository implements AuthRepository {
  JourneyAuthRepository({Result<AuthSession>? answer})
    : answer = answer ?? Result<AuthSession>.of(journeySession);

  Result<AuthSession> answer;

  int calls = 0;

  @override
  Future<Result<AuthSession>> getCurrentSession() async {
    calls++;
    return answer;
  }

  @override
  Future<Result<AuthSession>> signIn({
    required String email,
    required String password,
    required UserRole role,
  }) async => getCurrentSession();

  @override
  Future<Result<void>> signOut() async => const Right<Failure, void>(null);
}

final class JourneyStreakRepository implements StreakRepository {
  JourneyStreakRepository({
    Result<StreakSummary>? summaryAnswer,
    Result<List<StreakHistoryEntry>>? historyAnswer,
  }) : summaryAnswer =
           summaryAnswer ?? Result<StreakSummary>.of(journeySummary),
       historyAnswer =
           historyAnswer ?? Result<List<StreakHistoryEntry>>.of(journeyHistory);

  Result<StreakSummary> summaryAnswer;

  Result<List<StreakHistoryEntry>> historyAnswer;

  int summaryCalls = 0;

  int historyCalls = 0;

  bool holdSummary = false;

  @override
  Future<Result<StreakSummary>> summary() {
    summaryCalls++;
    if (holdSummary) {
      return Completer<Result<StreakSummary>>().future;
    }
    return Future<Result<StreakSummary>>.value(summaryAnswer);
  }

  @override
  Future<Result<List<StreakHistoryEntry>>> history() {
    historyCalls++;
    return Future<Result<List<StreakHistoryEntry>>>.value(historyAnswer);
  }
}

final class CountingMedalRepository implements MedalRepository {
  CountingMedalRepository([MedalRepository? inner])
    : _inner = inner ?? MedalRepositoryImpl(MedalLocalDataSource());

  final MedalRepository _inner;

  int calls = 0;

  @override
  Future<Result<MedalShelf>> shelf() {
    calls++;
    return _inner.shelf();
  }
}

final class JourneyHarness {
  const JourneyHarness({
    required this.cubit,
    required this.auth,
    required this.streaks,
    required this.medals,
  });

  final JourneyCubit cubit;

  final JourneyAuthRepository auth;

  final JourneyStreakRepository streaks;

  final CountingMedalRepository medals;
}

JourneyHarness journeyHarness({
  Result<AuthSession>? session,
  Result<StreakSummary>? summary,
  Result<List<StreakHistoryEntry>>? history,
  Result<int>? stars,
  MedalRepository? medals,
  bool holdSummary = false,
}) {
  final JourneyAuthRepository auth = JourneyAuthRepository(answer: session);
  final JourneyStreakRepository streaks = JourneyStreakRepository(
    summaryAnswer: summary,
    historyAnswer: history,
  )..holdSummary = holdSummary;
  final CountingMedalRepository shelf = CountingMedalRepository(medals);

  final JourneyCubit cubit = JourneyCubit(
    getReaderSession: GetJourneyReaderSession(auth),
    loadStreakSummary: LoadJourneyStreakSummary(streaks),
    loadStreakHistory: LoadJourneyStreakHistory(streaks),
    medalRepository: shelf,
  );
  addTearDown(cubit.close);

  return JourneyHarness(
    cubit: cubit,
    auth: auth,
    streaks: streaks,
    medals: shelf,
  );
}

void registerJourneyCubit(JourneyCubit cubit) {
  getIt.registerSingleton<JourneyCubit>(cubit);
  addTearDown(() => getIt.unregister<JourneyCubit>());
}

Future<void> settleJourney(WidgetTester tester) async {
  for (int frame = 0; frame < 4; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

Future<AppRouter> pumpJourney(
  WidgetTester tester,
  JourneyHarness harness, {
  Locale locale = const Locale('en'),
  Size size = kAmbientSurface,
}) async {
  registerJourneyCubit(harness.cubit);

  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final AppRouter router = AppRouter(
    FakeAuthStatus(),
    _SilentAuthChanges(),
    testRoleAccess(),
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(routerHost(router, locale: locale));
  await pumpUntilFound(tester, find.byType(HomePage));

  router.pop();
  await pumpUntilGone(tester, find.byType(HomePage));

  unawaited(router.pushPath(AppRoutes.journey));
  await pumpUntilFound(tester, find.byType(JourneyPage));
  await settleJourney(tester);

  return router;
}

final class _SilentAuthChanges extends ReevaluateListenable {}
