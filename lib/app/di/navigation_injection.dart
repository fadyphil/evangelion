import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/router/app_router.dart';
import 'package:evangelion/app/settings_handle.dart';
import 'package:evangelion/core/domain/repositories/cheer_repository.dart';
import 'package:evangelion/core/navigation/auth_status.dart';
import 'package:evangelion/core/navigation/role_access.dart';
import 'package:evangelion/features/auth/domain/usecases/get_current_session.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_in.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_out.dart';
import 'package:evangelion/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:evangelion/features/home/domain/usecases/get_reader_session.dart';
import 'package:evangelion/features/home/domain/usecases/load_last_light.dart';
import 'package:evangelion/features/home/domain/usecases/load_library_catalogue.dart';
import 'package:evangelion/features/home/domain/usecases/load_streak_summary.dart';
import 'package:evangelion/features/home/domain/usecases/load_today_reading.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/journey/domain/medal_repository.dart';
import 'package:evangelion/features/journey/domain/usecases/get_journey_reader_session.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_history.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_summary.dart';
import 'package:evangelion/features/journey/presentation/bloc/journey_cubit.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/get_board_reader_session.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/load_leaderboard.dart';
import 'package:evangelion/features/leaderboard/presentation/bloc/leaderboard_cubit.dart';
import 'package:evangelion/features/quiz/domain/usecases/refresh_session_questions.dart';
import 'package:evangelion/features/quiz/domain/usecases/start_session.dart';
import 'package:evangelion/features/quiz/domain/usecases/submit_answer.dart';
import 'package:evangelion/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:evangelion/features/reading/domain/usecases/load_scripture.dart';
import 'package:evangelion/features/reading/presentation/bloc/reading_cubit.dart';
import 'package:evangelion/features/servant/domain/usecases/commit_questions.dart';
import 'package:evangelion/features/servant/domain/usecases/generate_ai_draft.dart';
import 'package:evangelion/features/servant/domain/usecases/load_daily_report.dart';
import 'package:evangelion/features/servant/domain/usecases/schedule_reading.dart';
import 'package:evangelion/features/servant/presentation/cubit/question_authoring_cubit.dart';
import 'package:evangelion/features/servant/presentation/cubit/schedule_reading_cubit.dart';
import 'package:evangelion/features/servant/presentation/cubit/servant_report_cubit.dart';
import 'package:evangelion/features/settings/domain/usecases/get_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/update_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';

void configureNavigation() {
  final AuthBloc authBloc = AuthBloc(
    signIn: getIt<SignIn>(),
    getCurrentSession: getIt<GetCurrentSession>(),
    signOut: getIt<SignOut>(),
  );

  final HomeBloc homeBloc = HomeBloc(
    loadTodayReading: getIt<LoadTodayReading>(),
    loadStreakSummary: getIt<LoadStreakSummary>(),
    loadLastLight: getIt<LoadLastLight>(),
    loadLibraryCatalogue: getIt<LoadLibraryCatalogue>(),
    getReaderSession: getIt<GetReaderSession>(),
  );

  final ReadingCubit readingCubit = ReadingCubit(
    loadScripture: getIt<LoadScripture>(),
  );

  final LeaderboardCubit leaderboardCubit = LeaderboardCubit(
    loadLeaderboard: getIt<LoadLeaderboard>(),
    getReaderSession: getIt<GetBoardReaderSession>(),
    cheerRepository: getIt<CheerRepository>(),
  );

  final JourneyCubit journeyCubit = JourneyCubit(
    getReaderSession: getIt<GetJourneyReaderSession>(),
    loadStreakSummary: getIt<LoadJourneyStreakSummary>(),
    loadStreakHistory: getIt<LoadJourneyStreakHistory>(),
    medalRepository: getIt<MedalRepository>(),
  );

  final QuizBloc quizBloc = QuizBloc(
    startSession: getIt<StartSession>(),
    refreshSessionQuestions: getIt<RefreshSessionQuestions>(),
    submitAnswer: getIt<SubmitAnswer>(),
  );

  final SettingsCubit settingsCubit = SettingsCubit(
    getSettings: getIt<GetSettings>(),
    updateSettings: getIt<UpdateSettings>(),
  );

  final SettingsHandle settingsHandle = SettingsHandle(
    read: () => settingsCubit.state.settings,
    write: settingsCubit.apply,
  );

  final ServantReportCubit servantReportCubit = ServantReportCubit(
    loadDailyReport: getIt<LoadDailyReport>(),
  );
  final ScheduleReadingCubit scheduleReadingCubit = ScheduleReadingCubit(
    scheduleReading: getIt<ScheduleReading>(),
  );
  final QuestionAuthoringCubit questionAuthoringCubit = QuestionAuthoringCubit(
    commitQuestions: getIt<CommitQuestions>(),
    generateAiDraft: getIt<GenerateAiDraft>(),
  );

  getIt
    ..registerSingleton<AuthBloc>(authBloc)
    ..registerSingleton<HomeBloc>(homeBloc)
    ..registerSingleton<ReadingCubit>(readingCubit)
    ..registerSingleton<LeaderboardCubit>(leaderboardCubit)
    ..registerSingleton<JourneyCubit>(journeyCubit)
    ..registerSingleton<QuizBloc>(quizBloc)
    ..registerSingleton<SettingsCubit>(settingsCubit)
    ..registerSingleton<SettingsHandle>(settingsHandle)
    ..registerSingleton<ServantReportCubit>(servantReportCubit)
    ..registerSingleton<ScheduleReadingCubit>(scheduleReadingCubit)
    ..registerSingleton<QuestionAuthoringCubit>(questionAuthoringCubit)
    ..registerLazySingleton<AuthStatus>(() => BlocAuthStatus(authBloc))
    ..registerLazySingleton<ReevaluateListenable>(
      () => ReevaluateListenable.stream(authBloc.stream),
    )
    ..registerLazySingleton<AppRouter>(
      () => AppRouter(
        getIt<AuthStatus>(),
        getIt<ReevaluateListenable>(),
        getIt<RoleAccess>(),
      ),
    );

  _clearHomeStateOnSignOut(authBloc, homeBloc);
}

void _clearHomeStateOnSignOut(AuthBloc auth, HomeBloc home) {
  auth.stream.listen((AuthState state) {
    if (state.status == AuthSessionStatus.signedOut) {
      home.add(const HomeCleared());
    }
  });
}

final class BlocAuthStatus implements AuthStatus {
  const BlocAuthStatus(this._bloc);

  final AuthBloc _bloc;

  @override
  bool get isAuthenticated => _bloc.state.isSignedIn;
}
