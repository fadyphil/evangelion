import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/app.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/di/navigation_injection.dart';
import 'package:evangelion/app/router/app_router.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/design_system/effects/neural_motion.dart';
import 'package:evangelion/core/design_system/theme/eva_theme_dark.dart';
import 'package:evangelion/core/design_system/theme/eva_theme_light.dart';
import 'package:evangelion/core/design_system/tokens/eva_motion.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/domain/entities/submit_result.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/domain/repositories/leaderboard_repository.dart';
import 'package:evangelion/core/domain/repositories/reading_repository.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/core/navigation/auth_status.dart';
import 'package:evangelion/core/navigation/role_access.dart';
import 'package:evangelion/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:evangelion/features/auth/data/repositories/fake_auth_repository.dart';
import 'package:evangelion/features/auth/domain/usecases/get_current_session.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_in.dart';
import 'package:evangelion/features/auth/domain/usecases/sign_out.dart';
import 'package:evangelion/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:evangelion/features/auth/presentation/pages/login_page.dart';
import 'package:evangelion/features/home/data/datasources/library_catalogue_local_data_source.dart';
import 'package:evangelion/features/home/domain/library_book.dart';
import 'package:evangelion/features/home/domain/library_catalogue_repository.dart';
import 'package:evangelion/features/home/domain/usecases/get_reader_session.dart';
import 'package:evangelion/features/home/domain/usecases/load_last_light.dart';
import 'package:evangelion/features/home/domain/usecases/load_library_catalogue.dart';
import 'package:evangelion/features/home/domain/usecases/load_streak_summary.dart';
import 'package:evangelion/features/home/domain/usecases/load_today_reading.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/leaderboard/data/datasources/cheer_local_data_source.dart';
import 'package:evangelion/features/leaderboard/data/repositories/local_cheer_repository.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/get_board_reader_session.dart'
    as leaderboard;
import 'package:evangelion/features/leaderboard/domain/usecases/load_leaderboard.dart';
import 'package:evangelion/features/leaderboard/presentation/bloc/leaderboard_cubit.dart';
import 'package:evangelion/features/quiz/domain/usecases/refresh_session_questions.dart';
import 'package:evangelion/features/quiz/domain/usecases/start_session.dart';
import 'package:evangelion/features/quiz/domain/usecases/submit_answer.dart';
import 'package:evangelion/features/quiz/presentation/bloc/quiz_bloc.dart';
import 'package:evangelion/features/reading/domain/usecases/load_scripture.dart';
import 'package:evangelion/features/reading/presentation/bloc/reading_cubit.dart';
import 'package:evangelion/features/servant/domain/entities/commit_result.dart';
import 'package:evangelion/features/servant/domain/entities/question_draft.dart';
import 'package:evangelion/features/servant/domain/entities/reading_schedule.dart';
import 'package:evangelion/features/servant/domain/entities/schedule_result.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_admin_repository.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_report_repository.dart';
import 'package:evangelion/features/servant/domain/usecases/commit_questions.dart';
import 'package:evangelion/features/servant/domain/usecases/generate_ai_draft.dart';
import 'package:evangelion/features/servant/domain/usecases/load_daily_report.dart';
import 'package:evangelion/features/servant/domain/usecases/schedule_reading.dart';
import 'package:evangelion/features/servant/presentation/cubit/question_authoring_cubit.dart';
import 'package:evangelion/features/servant/presentation/cubit/schedule_reading_cubit.dart';
import 'package:evangelion/features/servant/presentation/cubit/servant_report_cubit.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_harness.dart';

/// The navigation graph plus the root widget, as one fixture.
///
/// ## WHY A HARNESS AND NOT A `setUp` IN EACH SUITE
///
/// `EvangelionApp` resolves `AppRouter` out of the locator, so pumping it without
/// the graph registered throws `StateError: AppRouter is not registered` — and
/// that is the *point* of the app's design, so a suite cannot route around it by
/// building a router of its own. Three suites need the same steps (register,
/// pump, settle) and getting the first subtly wrong is how two routers end up in
/// a test, which is the exact hazard `app.dart`'s doc comment is about.
///
/// Same reasoning `test/support/project_import_graph.dart` records: one copy of a
/// fixture, so the copies cannot drift.
Future<void> pumpApp(WidgetTester tester, {Locale? locale}) async {
  // Guarded, because `configureNavigation()` rejects a duplicate registration and
  // a suite that already configured the graph — `navigation_injection_test.dart` —
  // would otherwise fail here for a reason that has nothing to do with what it is
  // testing. The guard is on *presence*, not on a flag, so it cannot paper over a
  // graph that is missing the router: `isRegistered` would be false and the call
  // would happen.
  //
  // **The pure-Dart graph is configured first, and it is no longer optional.**
  // Phase 4's `configureNavigation()` read nothing from the locator, so a router
  // test could skip the whole app graph. It reads `AuthBloc` now — the bloc cannot
  // be generated, because the only import that reaches it re-exports Flutter
  // (AGENT_CONTEXT §9, decision 11) — so the ordering `bootstrapApp` documents
  // ("graph first, router second") became load-bearing rather than advisory.
  // `navigation_injection_test.dart` asserts that dependency in the failing
  // direction, so this call is not a convenience.
  if (!getIt.isRegistered<GetIt>()) {
    await configureDependencies();
  }
  if (!getIt.isRegistered<AppRouter>()) {
    configureNavigation();
  }
  // **The settings pair, guarded and after the router.** `EvangelionApp.initState`
  // resolves its `SettingsCubit` from the locator, and `/settings` resolves it again in
  // `build` — so a suite that configures a **partial** graph (which
  // `navigation_injection_test.dart` is about, and `auth_guard_test.dart` does for its
  // `/settings` arm) used to throw `StateError: SettingsCubit is not registered` out of
  // `build`, which reads as a broken route rather than as a missing fixture.
  //
  // **After** `configureNavigation()` on purpose: production registers both the handle and
  // the cubit in one function, so running this first would have `settingsHarness` win and
  // the graph under test would never be the production one. The guard means production's
  // registrations are what this app test runs against whenever the graph was configured
  // whole, and only a deliberately partial one is filled in here.
  if (!getIt.isRegistered<SettingsCubit>()) {
    settingsHarness(loadImmediately: false);
  }
  // **The sixth registration, and the first one an *interim* chrome made
  // necessary.** `CommunionPage` resolves its `LeaderboardCubit` from the locator
  // like every other page, and `/` used to reach it through `SealFab`'s interim
  // item — the redesign's dock is where the board belongs, and Phase 6 made it a
  // **tab** of the shell, so the dock's own slot reaches it now. The sixth cost of
  // the pattern above was paid by a `StateError` out of `build` rather than by a
  // red assertion.
  //
  // Task 5.5 renames the route to `/communion` and rebuilds the screen; this
  // registration survives it, because the page keeps resolving from the locator.
  if (!getIt.isRegistered<LeaderboardCubit>()) {
    registerTestLeaderboardCubit();
  }
  await tester.pumpWidget(EvangelionApp(locale: locale));
  await pumpUntilFound(tester, find.byType(LoginPage));

  // WHY THE ASSERTION IS HERE RATHER THAN AT EACH CALL SITE. `pumpApp` is called
  // for claims about the SHELL — the title, the localisations, the theme, the
  // absence of `home:` — and every one of those is satisfiable by an app that
  // rendered no page at all: `MaterialApp` is in the tree, its `routerConfig` is
  // non-null, and `find.byType(LoginPage)` matches nothing. `pumpUntilFound`
  // gives up silently after 12 frames, so before this assertion
  // `app_test.dart`'s "is titled Evangelion" and "runs without exceptions" both
  // passed on a blank frame.
  expect(
    find.byType(LoginPage),
    findsOneWidget,
    reason:
        'pumpApp means "the app is up and on its entry route"; a blank frame '
        'would satisfy every claim the callers make about the shell',
  );
}

/// The app shell the router and guard suites mount.
///
/// Deliberately not `EvangelionApp`: those suites are about the router and the
/// guard, and `EvangelionApp` resolves the router **from the locator**, so using it
/// would replace the substituted router under test with the injected one. A shell
/// keeps each assertion pointing at one thing, and `app_test.dart` owns the claim
/// that the real app uses the resolved router.
///
/// ## IT DOES INSTALL THE EVA THEME, BECAUSE A ROUTE MUST RENDER
///
/// Phase 4's shell could be a bare `MaterialApp.router`, because the six stub pages
/// were a `Scaffold` and an `AppBar`. Phase 5's `/login` is a real screen and
/// `context.colors` asserts that `EvaColors` is on the theme
/// (`eva_colors.dart:294`), so a bare `MaterialApp` fails with
/// "EvaColors is missing from this ThemeData" **inside `NeuralScaffold.build`**.
///
/// The same two-palette, dark-first arrangement `app.dart` uses, so what these
/// suites render is what the app renders. That is not a change of subject: a route
/// that cannot mount is not a route, and the alternative — stubbing `/login` back
/// out of the router — would leave the router untested against the only screen it
/// really has.
///
/// It was `host` in `auth_guard_test.dart` and `routerHost` in
/// `app_router_test.dart`: the same widget, the same doc comment, two names.
/// One name, here, beside the other shared fixture.
///
/// ## IT REGISTERS THE `AuthBloc`, AND THAT IS A SIDE EFFECT WORTH NAMING
///
/// Every route a router can land on includes `/login`, and `LoginPage` resolves its
/// bloc from the locator — so mounting the real router mounts a real `LoginPage`,
/// and a locator without an `AuthBloc` throws `StateError: AuthBloc is not
/// registered` **inside `build`**. Registering it here rather than in each of the
/// twelve call sites keeps the two together: a shell that cannot mount the routes
/// it exists to route to is not a shell.
///
/// It is registration and not `configureNavigation()`, because these suites
/// substitute their own `AuthStatus` and listenable and that function rejects a
/// duplicate registration. `registerTestAuthBloc` supplies exactly the one piece
/// they do not own, and `addTearDown`s it.
Widget routerHost(AppRouter router, {Locale? locale}) {
  if (!getIt.isRegistered<AuthBloc>()) {
    registerTestAuthBloc();
  }
  // **The same obligation, one route over.** Phase 6 made `/` resolve its
  // `HomeBloc` from the locator for the reason `LoginPage` resolves its `AuthBloc`:
  // a page that created its own would have one set of repository results per mount,
  // and a retry has to be able to replace them. So every router test that can land
  // on `/` needs a `HomeBloc` in the graph, and the two registrations live together
  // so a third page cannot be added without the next reader seeing this line.
  if (!getIt.isRegistered<HomeBloc>()) {
    registerTestHomeBloc();
  }
  // **The third registration, for the same reason.** `ReadingPage` resolves its
  // `ReadingCubit` from the locator exactly as `HomePage` resolves its `HomeBloc` and
  // `LoginPage` its `AuthBloc`, so a router test that lands on `/reading` needs one in
  // the graph or the page throws a `StateError` out of `build`. Adding it here rather
  // than at each call site is the point of the paragraph above.
  if (!getIt.isRegistered<ReadingCubit>()) {
    registerTestReadingCubit();
  }
  // **The fourth registration, for the same reason, and it is the one that would
  // have been forgotten.** `QuizPage` resolves its `QuizBloc` from the locator —
  // `passed ?? getIt<QuizBloc>()` — so a router test that lands on `/quiz` throws a
  // `StateError` out of `build` without one. That is not hypothetical: three suites
  // (`home_navigation_test.dart` twice, `reading_navigation_test.dart` once) pushed
  // `/quiz` for four phases while it was a stub that read nothing, and all three
  // went red on the same day the screen was built. The three registrations above
  // each cost a red test to discover; this one is written down instead.
  //
  // `registerSingleton` for production's reason (`navigation_injection.dart`'s
  // `QuizBloc` section): it holds `lastResult`, and a second instance would be an
  // empty one.
  if (!getIt.isRegistered<QuizBloc>()) {
    registerTestQuizBloc();
  }
  // **The fifth registration, for the same reason, and the only one that is TWO
  // registrations.** `SettingsPage` resolves its `SettingsCubit` from the locator, and
  // `/reading` resolves a `SettingsHandle` through `SettingsScope.of`'s fallback — so a
  // router test that lands on `/settings` needs the cubit *and* a handle wired to it, or
  // it throws a `StateError` out of `build`. Both are registered by `settingsHarness()`,
  // which is also where the subscription that rebuilds the app lives; registering them
  // here rather than at each of the two call sites is the paragraph above's whole point.
  //
  // **`loadImmediately: false`**, because `routerHost` is called from a test body but the
  // cubit has to be present *before* the route builds, and `settingsHarness`'s convenience
  // load is `unawaited`. A router test that needs a setting in the store seeds it with
  // `initial:`, which is the difference between "the store holds it" and "the cubit
  // holds it" — and only the first survives a restart.
  if (!getIt.isRegistered<SettingsCubit>()) {
    settingsHarness(loadImmediately: false);
  }
  // **The sixth registration, and the first one an *interim* chrome made
  // necessary.** `CommunionPage` resolves its `LeaderboardCubit` from the locator
  // like every other page, and `/` used to reach it through `SealFab`'s interim
  // item — the redesign's dock is where the board belongs, and Phase 6 made it a
  // **tab** of the shell, so the dock's own slot reaches it now. The sixth cost of
  // the pattern above was paid by a `StateError` out of `build` rather than by a
  // red assertion.
  //
  // Task 5.5 renames the route to `/communion` and rebuilds the screen; this
  // registration survives it, because the page keeps resolving from the locator.
  if (!getIt.isRegistered<LeaderboardCubit>()) {
    registerTestLeaderboardCubit();
  }
  // **The portal's own registrations, and the reason they are here.**
  //
  // `ServantHomePage` resolves its `RoleAccess` from the locator — `null` means
  // "the app's own" — and the three portal screens resolve their cubits the
  // same way every other page resolves its bloc. So a router test that lands on
  // `/servant` needs a **role seam** in the graph, and one that lands on
  // `/servant/report` needs a **cubit**.
  //
  // **And the role seam is registered only if it is absent**, so a suite that
  // wants a particular role registers its own **first** and the router it builds
  // is handed the same instance. Two instances would be two answers to "may
  // this reader be offered this screen?" — the guard's and the hub's — which is
  // the whole defect the seam exists to prevent.
  if (!getIt.isRegistered<RoleAccess>()) {
    registerTestRoleAccess(testRoleAccess());
  }
  if (!getIt.isRegistered<ServantReportCubit>()) {
    registerTestServantReportCubit();
  }
  if (!getIt.isRegistered<ScheduleReadingCubit>()) {
    registerTestScheduleReadingCubit();
  }
  if (!getIt.isRegistered<QuestionAuthoringCubit>()) {
    registerTestQuestionAuthoringCubit();
  }
  // `NeuralMotionScope` above the app, for the same reason `app.dart` mounts it
  // there: §13.2 mitigation 2 puts the three shared ambient controllers in ONE
  // `TickerProviderStateMixin` host above `MaterialApp`, so a screen never
  // constructs one and there is nothing for it to forget to dispose.
  //
  // It is also **why these suites cannot use `pumpAndSettle`**: three `repeat()`ing
  // controllers mean "settled" never arrives. They use [pumpUntilFound] instead,
  // which is the whole reason that helper exists.
  return NeuralMotionScope(
    child: MaterialApp.router(
      routerConfig: router.config(reevaluateListenable: router.authChanges),
      theme: EvaThemeLight.theme,
      darkTheme: EvaThemeDark.theme,
      themeMode: ThemeMode.dark,
      // Phase 6 needed the app's own delegate trio and locale pair, and for the same
      // reason the theme is installed above: `HomePage` reads
      // `Localizations.localeOf(context)` to resolve the `ReadingLanguage` the
      // reading is requested in, and a `MaterialApp` with no
      // `localizationsDelegates` installs no `_LocalizationsScope` at all — so
      // `Localizations.localeOf` **throws** rather than returning a default.
      //
      // The pair is `app.dart`'s, not a convenient one: `supportedLocales` must list
      // `ar` or `MaterialApp` resolves it back to `en`, which is the harness bug
      // `login_harness.dart` already records.
      //
      // **`locale` is Phase 6's addition, and it is a parameter rather than a
      // `Localizations` wrapper for a measured reason.** `MaterialApp` installs its
      // own `_LocalizationsScope` as a **descendant** of anything wrapped around it,
      // so a `Localizations` widget above this one is shadowed and silently
      // ineffective — a wrapper that looks like it works and does not. With
      // [locale] null the app resolves the platform locale, which is every existing
      // caller's situation, so the default changes nothing for them.
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
    ),
  );
}

/// Advances [tester] in screen-transition steps until [finder] matches.
///
/// ## WHY NOT `pumpAndSettle`, WHICH IS THE OBVIOUS TOOL
///
/// It times out, and the reason is structural rather than incidental:
/// `NeuralMotionScope` hosts three `repeat()`ing `AnimationController`s
/// (float, hue, aurora — `09-quality-gates.md` §13 mitigation 2), so the
/// scheduler always has another frame queued and "settled" never arrives. The
/// same lesson Phase 2 learned about themes in reverse: the fix is not to pump
/// less, it is to pump a *known amount*.
///
/// The step is [EvaMotion.screen] — 250ms, the length of the route transition
/// the router actually runs, so each pump covers exactly one transition rather
/// than an arbitrary slice of it.
///
/// ## WHY A BOUNDED LOOP RATHER THAN A FIXED NUMBER OF PUMPS
///
/// A cold launch needs two frames (mount, then the guard's asynchronous redirect
/// pushes the login route); resuming a redirect after `onResult(true)` needs
/// three (the stack updates, then the incoming page mounts, then the login route
/// finishes animating out). Hard-coding either count would be a number that is
/// wrong the moment auto_route changes when a removal animation starts — and a
/// wrong constant here fails as a flaky "expected LoginPage, found none" in a
/// suite three files away from the cause.
///
/// [limit] is 12 frames — 3 seconds, three orders of magnitude past any of the
/// sequences above — and the caller asserts on the finder afterwards, so a
/// give-up is a test failure rather than a silent pass.
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  int limit = 12,
}) async {
  for (int frame = 0; frame < limit; frame++) {
    if (finder.evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(EvaMotion.screen);
  }
}

/// Advances [tester] until [finder] no longer matches.
///
/// The mirror of [pumpUntilFound], and needed for the same reason: a redirect
/// that resumes *removes* a route, and the removal takes a transition of its own,
/// so asserting `findsNothing` one frame after the resume would read a
/// still-animating page as a failure.
Future<void> pumpUntilGone(
  WidgetTester tester,
  Finder finder, {
  int limit = 12,
}) async {
  for (int frame = 0; frame < limit; frame++) {
    if (finder.evaluate().isEmpty) {
      return;
    }
    await tester.pump(EvaMotion.screen);
  }
}

/// The auth-change signal, fired by hand.
///
/// `ReevaluateListenable` rather than `ReevaluateListenable.stream(...)` over a
/// `StreamController`, and the difference is the point: what the router consumes
/// is a `Listenable`, so a test that drives `notifyListeners` directly exercises
/// the whole production contract with nothing in between. Phase 5's real signal
/// is the bloc's stream wrapped in auto_route's own factory.
///
/// It also removes the `close_sinks` dance a `StreamController` would need: a
/// controller created in one place and closed in another is two places to forget,
/// and forgetting one leaks a listener into whichever test runs next.
final class ManualAuthChanges extends ReevaluateListenable {
  /// Announces that the session changed.
  void fire() => notifyListeners();
}

/// A session a test can flip, standing in for Phase 5's `AuthBloc`-backed one.
///
/// Mutable on purpose. The guard reads the same instance on every navigation and
/// on every stack re-evaluation, so flipping this is how a test simulates a
/// login or a logout without a bloc — the seam Phase 5 fills.
///
/// ## ONE FAKE, THREE SUITES, AND THE `reads` COUNTER IS WHY
///
/// This started as three near-identical classes — this one, plus a private copy in
/// `app_router_test.dart` and another in `auth_guard_test.dart`. The only things
/// that differed were the fields each suite happened to touch. [reads] is what
/// earns the merge: a test that wants to know whether the guard ran at all has no
/// other observable, so the counter belongs to the shared fake rather than to one
/// suite's copy of it.
final class FakeAuthStatus implements AuthStatus {
  FakeAuthStatus({this.authenticated = true});

  /// What the app currently believes. Flip it to simulate a sign-in or a sign-out.
  bool authenticated;

  /// How many times the guard has asked [isAuthenticated].
  ///
  /// A measurement of how many times the guard ran, which is the only way to
  /// observe re-evaluation from outside a guard: `resolver.isReevaluating` is set
  /// inside auto_route.
  int reads = 0;

  @override
  bool get isAuthenticated {
    reads++;
    return authenticated;
  }
}

/// The role seam a router that is **not** about the portal is built over.
///
/// ## WHY THE DEFAULT IS A `kid`
///
/// Because a `kid` is refused **every** portal route, so a suite that is not
/// about the portal never has to think about the role at all — and the refusal
/// is the right answer for a suite that pushes `/reading` and asserts the
/// reader's own screen. The portal's own suites pass their **own** seam, and
/// `app_router_test.dart`'s negative control is the one that proves a `kid`
/// cannot reach `/servant`.
///
/// **A `LiveRoleAccess`, not a hand-written fake**, so the seam under test is
/// the production one — `role_access.dart`'s own contract is that the grant
/// table is consulted in exactly one place, and a hand-written answer would be a
/// second place.
RoleAccess testRoleAccess([UserRole role = UserRole.kid]) =>
    LiveRoleAccess(() => role);

/// Registers the `AuthBloc` [LoginPage] resolves, and returns it.
///
/// ## WHY A SEPARATE STEP
///
/// `LoginPage` resolves its bloc from the locator when the router builds it — a
/// page that created its own would have one session per mount, and the navigation
/// guard reads the *locator's*. So every test that mounts the real `LoginPage`
/// through `AppRouter` needs an `AuthBloc` in the graph.
///
/// The router suites (`app_router_test.dart`, `auth_guard_test.dart`) register
/// `AuthStatus`, `ReevaluateListenable` and `AppRouter` **by hand**, because the
/// whole point of those suites is to substitute a controllable session — and
/// `configureNavigation()` rejects a duplicate registration. They therefore cannot
/// call it, and this is the one piece of the graph they have to supply themselves.
///
/// **Built inside the caller's zone**, which for a `testWidgets` means inside the
/// test body: a bloc created in `setUp` does not deliver its events into the fake
/// async zone `tester.pump()` drains. `login_page_test.dart` records the
/// measurement.
AuthBloc registerTestAuthBloc() {
  final FakeAuthRepository repository = FakeAuthRepository(
    AuthLocalDataSource(),
  );
  final AuthBloc bloc = AuthBloc(
    signIn: SignIn(repository),
    getCurrentSession: GetCurrentSession(repository),
    signOut: SignOut(repository),
  );
  getIt.registerSingleton<AuthBloc>(bloc);
  addTearDown(() => getIt.unregister<AuthBloc>());
  addTearDown(bloc.close);
  return bloc;
}

/// Registers the `HomeBloc` [HomePage] resolves, and returns it.
///
/// The `HomeBloc` twin of [registerTestAuthBloc], over the same three fake ports,
/// and for the same two reasons: `HomePage` resolves its bloc from the locator, and
/// a bloc created in `setUp` does not deliver its events into the fake-async zone
/// `tester.pump()` drains (`login_harness.dart` records the measurement).
///
/// Built over **fakes**, not the live adapters, and that is what keeps the router
/// suites about the router: `HomePage` reaching `DioReadingRepository` in a widget
/// test would either open a socket to a live backend or fail, and a suite about
/// which route is on top would then depend on whether a backend happens to be
/// running. **Which host that is changed when the default base URL changed**
/// (ADR-0023) — the point of the fakes is that the answer is *a* host and not
/// *the* one.
///
/// No `Dio`, so this file stays importable from a suite that must not pull the
/// network stack into the graph it is asserting on.
/// A [LeaderboardRepository] answering the seeded **empty** board.
///
/// The real state of this endpoint, measured: scores only enter Redis through
/// `recordScore` on a successful submission, and submission cannot succeed against the
/// memory fallback. So an empty board is what a test graph gets unless it asks for
/// more — and asking for more is `StubLeaderboardRepository`'s job, not this file's.
final class _FakeLeaderboardRepository implements LeaderboardRepository {
  @override
  Future<Result<LeaderboardBoard>> board({
    required LeaderboardWindow window,
    required int limit,
  }) async => Result<LeaderboardBoard>.of(
    LeaderboardBoard(
      window: window,
      groupId: 3,
      rows: const <LeaderboardRow>[],
      standing: null,
      cohortSize: 0,
    ),
  );
}

HomeBloc registerTestHomeBloc() {
  final HomeBloc bloc = HomeBloc(
    loadTodayReading: LoadTodayReading(_FakeReadingRepository()),
    loadStreakSummary: LoadStreakSummary(_FakeStreakRepository()),
    getReaderSession: GetReaderSession(
      FakeAuthRepository(AuthLocalDataSource()),
    ),
    loadLastLight: LoadLastLight(_FakeStreakRepository()),
    loadLibraryCatalogue: LoadLibraryCatalogue(
      _FakeLibraryCatalogueRepository(),
    ),
  );
  getIt.registerSingleton<HomeBloc>(bloc);
  addTearDown(() => getIt.unregister<HomeBloc>());
  addTearDown(bloc.close);
  return bloc;
}

/// Registers the `ReadingCubit` [ReadingPage] resolves, and returns it.
///
/// The third of the three, and the first whose state a **reader** sets rather than a
/// repository fills: the font step lives for the life of the cubit because Phase 7 has
/// no `SettingsRepository` (see `reading_cubit.dart`). That is also why this is a
/// `registerSingleton` and not a factory — the same single-instance hazard
/// `registerTestHomeBloc`'s doc gives.
/// The fourth, and the only one of the four whose state a **reader** produces.
///
/// The three use cases share one fake, and the fake **fails** — `_FakeReadingRepository`
/// opens no socket, so this bloc reaches `failed`, not `ready`.
///
/// That is deliberate and it is the right answer here. A router suite is testing the
/// *navigation*, so it does not need a question; a bloc that answered a fabricated
/// success would render a real quiz and invite the next reader to assert on its
/// content, which is `quiz_page_test.dart`'s job and which has its own fixtures.
/// `Retry` on screen is a truthful report of what this graph can do.
QuizBloc registerTestQuizBloc() {
  final _FakeReadingRepository readings = _FakeReadingRepository();
  final QuizBloc bloc = QuizBloc(
    startSession: StartSession(readings),
    refreshSessionQuestions: RefreshSessionQuestions(readings),
    submitAnswer: SubmitAnswer(readings),
  );
  getIt.registerSingleton<QuizBloc>(bloc);
  addTearDown(() => getIt.unregister<QuizBloc>());
  addTearDown(bloc.close);
  return bloc;
}

/// The `LeaderboardCubit` twin, over a fake that fails like its siblings.
///
/// The route exists and its cubit resolves from the locator, so a router test that
/// lands on `/communion` — `home_navigation_test.dart`'s second seal arm — needs
/// one in the graph. The fake **fails**, like the other three, because a router suite
/// is about the route and a stubbed board would be a payload the next reader might
/// mistake for real.
LeaderboardCubit registerTestLeaderboardCubit() {
  final LeaderboardCubit cubit = LeaderboardCubit(
    loadLeaderboard: LoadLeaderboard(_FakeLeaderboardRepository()),
    getReaderSession: leaderboard.GetBoardReaderSession(
      FakeAuthRepository(AuthLocalDataSource()),
    ),
    cheerRepository: LocalCheerRepository(CheerLocalDataSource()),
  );
  getIt.registerSingleton<LeaderboardCubit>(cubit);
  addTearDown(() => getIt.unregister<LeaderboardCubit>());
  addTearDown(cubit.close);
  return cubit;
}

ReadingCubit registerTestReadingCubit() {
  final ReadingCubit cubit = ReadingCubit(
    loadScripture: LoadScripture(_FakeReadingRepository()),
  );
  getIt.registerSingleton<ReadingCubit>(cubit);
  addTearDown(() => getIt.unregister<ReadingCubit>());
  addTearDown(cubit.close);
  return cubit;
}

/// Registers the role seam the portal's guard and hub both read, and returns it.
///
/// **The ONE registration**, and that is the point: a router built over this
/// instance and a hub that resolves it from the locator are then reading the
/// same seam. Two instances would be two answers to *"may this reader be
/// offered this screen?"* — the guard's and the hub's — which is the whole
/// defect the seam exists to prevent.
///
/// A suite that wants a particular role registers its **own** seam here **first**
/// and hands the same instance to the router it builds. `routerHost` registers
/// the default only when the locator has none, so the suite's wins.
RoleAccess registerTestRoleAccess(RoleAccess access) {
  getIt.registerSingleton<RoleAccess>(access);
  addTearDown(() => getIt.unregister<RoleAccess>());
  return access;
}

/// Registers the [ServantReportCubit] `/servant/report` resolves, and returns it.
///
/// Over a fake that **fails**, like every other fake in this file: a router
/// suite is about the route, and a stubbed roster would be a payload the next
/// reader might mistake for real.
ServantReportCubit registerTestServantReportCubit() {
  final ServantReportCubit cubit = ServantReportCubit(
    loadDailyReport: LoadDailyReport(_FakeServantReportRepository()),
  );
  getIt.registerSingleton<ServantReportCubit>(cubit);
  addTearDown(() => getIt.unregister<ServantReportCubit>());
  addTearDown(cubit.close);
  return cubit;
}

/// Registers the [ScheduleReadingCubit] `/servant/schedule` resolves.
ScheduleReadingCubit registerTestScheduleReadingCubit() {
  final ScheduleReadingCubit cubit = ScheduleReadingCubit(
    scheduleReading: ScheduleReading(_FakeServantAdminRepository()),
  );
  getIt.registerSingleton<ScheduleReadingCubit>(cubit);
  addTearDown(() => getIt.unregister<ScheduleReadingCubit>());
  addTearDown(cubit.close);
  return cubit;
}

/// Registers the [QuestionAuthoringCubit] `/servant/questions` resolves.
QuestionAuthoringCubit registerTestQuestionAuthoringCubit() {
  final QuestionAuthoringCubit cubit = QuestionAuthoringCubit(
    commitQuestions: CommitQuestions(_FakeServantAdminRepository()),
    generateAiDraft: GenerateAiDraft(_FakeServantAdminRepository()),
  );
  getIt.registerSingleton<QuestionAuthoringCubit>(cubit);
  addTearDown(() => getIt.unregister<QuestionAuthoringCubit>());
  addTearDown(cubit.close);
  return cubit;
}

/// The [ServantReportRepository] twin of [_FakeReadingRepository].
final class _FakeServantReportRepository implements ServantReportRepository {
  @override
  Future<Result<ServantReport>> loadDailyReport({
    required int groupId,
    required String date,
  }) async => const Left<Failure, ServantReport>(
    Failure(
      kind: FailureKind.network,
      message: 'No roster: this harness does not open a socket.',
    ),
  );
}

/// The [ServantAdminRepository] twin, and the **second** fake in this file that
/// answers three methods.
final class _FakeServantAdminRepository implements ServantAdminRepository {
  @override
  Future<Result<ScheduleResult>> scheduleReading(
    ReadingSchedule schedule,
  ) async => const Left<Failure, ScheduleResult>(
    Failure(
      kind: FailureKind.network,
      message: 'No schedule: this harness does not open a socket.',
    ),
  );

  @override
  Future<Result<CommitResult>> commitQuestions({
    required String readingId,
    required List<QuestionDraft> questions,
  }) async => const Left<Failure, CommitResult>(
    Failure(
      kind: FailureKind.network,
      message: 'No commit: this harness does not open a socket.',
    ),
  );

  @override
  Future<Result<QuestionDraft>> generateAiDraft({
    required String readingId,
    required QuestionType type,
  }) async => const Left<Failure, QuestionDraft>(
    Failure(
      kind: FailureKind.network,
      message: 'No draft: this harness does not open a socket.',
    ),
  );
}

/// A [ReadingRepository] that answers a fixed reading.
///
/// Hand-written rather than a `mocktail` mock for the reason the LSP row in
/// `home_bloc_test.dart` gives: a mock implements whatever it is told to, so it can
/// satisfy the port and answer nothing. This one always answers, which is what
/// `routerHost`'s callers need — they are about the route, not about the payload.
final class _FakeReadingRepository implements ReadingRepository {
  @override
  Future<Result<ScriptureText>> todayScripture({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) async => const Left<Failure, ScriptureText>(
    Failure(
      kind: FailureKind.network,
      message: 'No reading: this harness does not open a socket.',
    ),
  );

  /// Narrowing, exactly as `DioReadingRepository.today` does — the port defines
  /// [today] in terms of [todayScripture], and a fake that answered the narrow
  /// method by a second route would be the one implementation in the tree that
  /// does not.
  @override
  Future<Result<TodayReading>> today({
    required ReadingLanguage language,
    bool forceRefresh = false,
  }) async => (await todayScripture(
    language: language,
    forceRefresh: forceRefresh,
  )).map((ScriptureText scripture) => scripture.toTodayReading());

  /// Phase 8's third port method, failing like its siblings: this harness is about
  /// routes and opens no socket, so a failure is the honest answer and a stubbed
  /// success would be a payload a reader of the harness could mistake for real.
  @override
  Future<Result<SubmitResult>> submitAnswer({
    required String readingId,
    required String questionId,
    required String answer,
  }) async => const Left<Failure, SubmitResult>(
    Failure(
      kind: FailureKind.network,
      message: 'No submit: this harness does not open a socket.',
    ),
  );
}

/// The [StreakRepository] twin of [_FakeReadingRepository].
final class _FakeStreakRepository implements StreakRepository {
  @override
  Future<Result<StreakSummary>> summary() async =>
      const Left<Failure, StreakSummary>(
        Failure(
          kind: FailureKind.network,
          message: 'No streak: this harness does not open a socket.',
        ),
      );

  /// `/streak`, added in Phase 5.2 for the last-light card, and failing like its
  /// sibling for the same reason: this harness is about routes, and a stubbed
  /// success would be a payload a reader could mistake for a live answer.
  @override
  Future<Result<List<StreakHistoryEntry>>> history() async =>
      const Left<Failure, List<StreakHistoryEntry>>(
        Failure(
          kind: FailureKind.network,
          message: 'No streak history: this harness does not open a socket.',
        ),
      );
}

/// The [LibraryCatalogueRepository] twin, and the one fake here that **succeeds**.
///
/// **A success, and the reason is the fiction.** The catalogue is ADR-0022's
/// invented data behind a port, and the shipped adapter answers it from a literal —
/// so a harness that failed it would render an `ErrorView` for a section the
/// production app never fails, and a suite mounting `/` here would see a screen the
/// app never shows. The real data source is used rather than a hand-written list, so
/// the carousel a router suite sees is the one a reader sees.
final class _FakeLibraryCatalogueRepository
    implements LibraryCatalogueRepository {
  @override
  Future<Result<List<LibraryBook>>> books() async =>
      Result<List<LibraryBook>>.of(
        const LibraryCatalogueLocalDataSource().books(),
      );
}

/// Empties the locator, so each test starts from a clean registration set.
///
/// `GetIt.instance` is a process-wide singleton, so a registration made by one
/// test is visible to every test that runs after it unless something resets it.
/// Called from `setUp` *and* `tearDown`: `setUp` alone leaves a graph behind for
/// whichever suite happens to be collected next, and `configureNavigation()`
/// rejects a duplicate registration, so the failure would surface somewhere
/// unrelated.
Future<void> resetServiceLocator() => getIt.reset();
