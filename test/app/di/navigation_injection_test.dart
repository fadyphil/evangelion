import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/app.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/di/navigation_injection.dart';
import 'package:evangelion/app/router/app_router.dart';
import 'package:evangelion/app/router/app_router.gr.dart';
import 'package:evangelion/app/router/role_guard.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/core/navigation/auth_status.dart';
import 'package:evangelion/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:evangelion/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:evangelion/features/auth/presentation/pages/login_page.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/home/presentation/pages/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';
import '../../support/settings_harness.dart';

void main() {
  setUp(() async {
    await resetServiceLocator();
    await configureDependencies();
  });
  tearDown(resetServiceLocator);

  group('the navigation registrations', () {
    setUp(configureNavigation);

    test('the router is registered', () {
      expect(getIt.isRegistered<AppRouter>(), isTrue);
    });

    test('the auth seam is registered, as its two halves', () {
      expect(getIt.isRegistered<AuthStatus>(), isTrue);
      expect(getIt.isRegistered<ReevaluateListenable>(), isTrue);
    });

    test('two lookups are the identical router', () {
      expect(getIt<AppRouter>(), same(getIt<AppRouter>()));
    });

    test('re-binding AuthStatus does not reach a router that already exists', () async {
      final FakeAuthStatus replacement = FakeAuthStatus(authenticated: false);

      expect(getIt<AuthStatus>(), isNot(same(replacement)));

      await getIt.unregister<AuthStatus>();
      getIt.registerSingleton<AuthStatus>(replacement);

      expect(getIt<AuthStatus>(), same(replacement));

      expect(
        identical(getIt<AppRouter>(), getIt<AppRouter>()),
        isTrue,
        reason:
            'the router is a singleton, so this documents that re-binding '
            'AuthStatus is NOT a live update — see bootstrapApp\'s step order',
      );
    });

    test(
      'the default seam reports no session, so a cold launch reaches login',
      () {
        expect(getIt<AuthStatus>().isAuthenticated, isFalse);
      },
    );

    test(
      'the change signal fires for a real state change, and nothing else',
      () async {
        final ReevaluateListenable changes = getIt<ReevaluateListenable>();
        final AuthBloc bloc = getIt<AuthBloc>();

        int notifications = 0;
        void listener() => notifications++;
        changes.addListener(listener);
        addTearDown(() => changes.removeListener(listener));

        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(
          notifications,
          isZero,
          reason:
              'nothing may announce a session change while there is no session to '
              'change. The signal subscribes to a bloc that has not emitted, so a '
              'notification here would mean the wiring itself is spurious',
        );

        bloc.add(const AuthStarted());
        await Future<void>.delayed(Duration.zero);
        await Future<void>.delayed(Duration.zero);

        expect(
          notifications,
          isPositive,
          reason:
              'a real state change must reach the router, or a sign-out would never '
              're-evaluate the stack and the guard would never notice',
        );
      },
    );

    test('configuring twice fails loudly rather than double-registering', () {
      expect(configureNavigation, throwsArgumentError);
    });

    test('and the bloc is a singleton, so there is one session to read', () {
      expect(getIt<AuthBloc>(), same(getIt<AuthBloc>()));
    });

    test(
      'and the router reads the LIVE role, so a session change moves the gate',
      () async {
        final AppRouter router = getIt<AppRouter>();
        final AuthLocalDataSource source = getIt<AuthLocalDataSource>();

        RoleGuard gateFor(String path) => router.routes
            .firstWhere((AutoRoute route) => route.path == path)
            .guards
            .whereType<RoleGuard>()
            .single;

        expect(
          gateFor(AppRoutes.servant).decideNow().decision,
          RoleGuardDecision.redirectToLanding,
          reason:
              'no session yet, so the role is the seed, and a kid is refused',
        );

        await source.writeSession(
          AuthSession(
            userId: kSeedUserId,
            email: kSeedEmail,
            displayName: kSeedDisplayName,
            initials: 'DM',
            createdAt: DateTime.utc(2026),
            role: UserRole.adminServant,
          ),
        );

        expect(
          gateFor(AppRoutes.servant).decideNow().decision,
          RoleGuardDecision.allow,
          reason:
              'a router that captured the role at construction would still refuse, '
              'and the portal would be unreachable for the reader who chose it',
        );
      },
    );
  });

  group('app.dart resolves the router rather than building one', () {
    testWidgets('the resolved router is the one that gets mounted', (
      WidgetTester tester,
    ) async {
      configureNavigation();
      final AppRouter registered = getIt<AppRouter>();

      await pumpApp(tester);

      expect(
        registered.navigatorKey.currentContext,
        isNotNull,
        reason:
            'the router the locator handed out is the one MaterialApp.router '
            'mounted, so there is no second router holding a stale session',
      );
    });

    testWidgets('and the mounted router exposes a live change signal', (
      WidgetTester tester,
    ) async {
      configureNavigation();
      final AppRouter registered = getIt<AppRouter>();

      await pumpApp(tester);

      expect(
        registered.authChanges.notifyListeners,
        returnsNormally,
        reason: 'the signal the mounted router listens to is still alive',
      );
    });

    testWidgets(
      'a session change announced through the resolved signal re-evaluates the '
      'mounted app',
      (WidgetTester tester) async {
        await resetServiceLocator();
        final FakeAuthStatus status = FakeAuthStatus();
        final ManualAuthChanges changes = ManualAuthChanges();
        final AppRouter router = AppRouter(status, changes, testRoleAccess());
        addTearDown(router.dispose);

        registerTestAuthBloc();

        registerTestHomeBloc();

        settingsHarness(loadImmediately: false);

        getIt
          ..registerLazySingleton<AuthStatus>(() => status)
          ..registerLazySingleton<ReevaluateListenable>(() => changes)
          ..registerLazySingleton<AppRouter>(() => router);

        await tester.pumpWidget(const EvangelionApp());
        await pumpUntilFound(tester, find.byType(HomePage));
        expect(find.byType(LoginPage), findsNothing);

        status.authenticated = false;
        changes.fire();
        await pumpUntilFound(tester, find.byType(LoginPage));
        await pumpUntilGone(tester, find.byType(HomePage));

        expect(find.byType(LoginPage), findsOneWidget);
        expect(find.byType(HomePage), findsNothing);
      },
    );

    testWidgets('the app lands on the login route on a cold launch', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      expect(find.byType(LoginPage), findsOneWidget);
      expect(_materialAppIn(tester).home, isNull, reason: 'there is no `home`');
    });
  });

  group('the hand-written registrations sit beside the generated ones', () {
    test('the generated core registrations and the navigation ones coexist', () async {
      await resetServiceLocator();
      await configureDependencies();
      configureNavigation();

      expect(
        getIt.isRegistered<GetIt>(),
        isTrue,
        reason: 'registered by the generated `injection.config.dart`',
      );
      expect(
        getIt<String>(instanceName: 'apiBaseUrl'),
        isNotNull,
        reason: 'also registered by the generated config',
      );
      expect(getIt.isRegistered<AppRouter>(), isTrue);
      expect(getIt.isRegistered<AuthStatus>(), isTrue);
      expect(getIt.isRegistered<ReevaluateListenable>(), isTrue);

      expect(
        getIt.isRegistered<AuthBloc>(),
        isTrue,
        reason:
            'hand-registered by configureNavigation — see that file for why a '
            'generated registration is impossible here',
      );
    });

    test('and configureNavigation now REQUIRES the generated graph, which it did not '
        'before Phase 5', () async {
      await resetServiceLocator();

      expect(
        configureNavigation,
        throwsA(
          isA<StateError>().having(
            (StateError e) => e.message,
            'message',
            contains('is not registered inside GetIt'),
          ),
        ),
        reason:
            'the hand-registered bloc is built from the generated use cases, so '
            'the generated graph has to exist first',
      );
    });

    test(
      'and the auth registrations are reachable from the same locator',
      () async {
        await resetServiceLocator();
        await configureDependencies();
        configureNavigation();

        final AuthBloc bloc = getIt<AuthBloc>();

        expect(bloc, same(getIt<AuthBloc>()));
        expect(
          getIt<AuthStatus>().isAuthenticated,
          bloc.state.isSignedIn,
          reason: 'the seam reads the bloc, it does not cache an answer',
        );
      },
    );

    test('and the seam follows the bloc when the session changes', () async {
      await resetServiceLocator();
      await configureDependencies();
      configureNavigation();

      final AuthBloc bloc = getIt<AuthBloc>();
      final AuthStatus seam = getIt<AuthStatus>();

      expect(bloc.state.isSignedIn, isFalse);
      expect(seam.isAuthenticated, isFalse);

      bloc.add(const AuthEmailChanged('david@evangelion.app'));
      bloc.add(const AuthPasswordChanged('correct horse'));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AuthSubmitted());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(
        bloc.state.isSignedIn,
        isTrue,
        reason:
            'the fixture is wrong if this is false — a value comparison against a '
            'bloc that never signed in would prove nothing',
      );
      expect(
        seam.isAuthenticated,
        isTrue,
        reason:
            'a seam that cached its cold-launch answer would still report false '
            'here, and every reader would be thrown back to /login after signing '
            'in successfully',
      );
    });
  });

  group('the cross-feature seam: sign-out empties `/`\'s state', () {
    test('sign-out empties the HomeBloc that holds the reader', () async {
      configureNavigation();

      final AuthBloc auth = getIt<AuthBloc>();
      final HomeBloc home = getIt<HomeBloc>();

      auth
        ..add(const AuthEmailChanged('david@evangelion.app'))
        ..add(const AuthPasswordChanged('correct horse'))
        ..add(const AuthSubmitted());
      await auth.stream.firstWhere((AuthState state) => state.isSignedIn);

      home.add(const HomeStarted(ReadingLanguage.english));
      await home.stream.firstWhere(
        (HomeState state) => state.readerStatus != HomeSectionStatus.loading,
      );
      expect(
        home.state.readerName,
        'David Mina',
        reason:
            'the premise: the seeded session\'s display name is in the bloc, so the '
            'assertion below is about the clear and not about a name that was never '
            'there',
      );

      auth.add(const AuthSignedOut());
      await auth.stream.firstWhere((AuthState state) => !state.isSignedIn);

      await home.stream.firstWhere(
        (HomeState state) => state == const HomeState(),
      );

      expect(home.state.readerName, isNull);
      expect(home.state.readerInitials, isNull);
      expect(home.state.reading, isNull);
      expect(home.state.streak, isNull);
    });

    test(
      'and a sign-IN does not, because the two are different states',
      () async {
        configureNavigation();

        final AuthBloc auth = getIt<AuthBloc>();
        final HomeBloc home = getIt<HomeBloc>();

        home.add(const HomeStarted(ReadingLanguage.english));
        await home.stream.firstWhere(
          (HomeState state) => state.readerStatus != HomeSectionStatus.loading,
        );

        auth
          ..add(const AuthEmailChanged('david@evangelion.app'))
          ..add(const AuthPasswordChanged('correct horse'))
          ..add(const AuthSubmitted());
        await auth.stream.firstWhere((AuthState state) => state.isSignedIn);

        await Future<void>.delayed(Duration.zero);

        expect(
          home.state,
          isNot(const HomeState()),
          reason:
              'sign-in is not a reset. `_clearHomeStateOnSignOut` tests '
              '`!state.isSignedIn`, so only the sign-out transition clears — and a '
              'listener on the wrong arm would empty `/` in the middle of a sign-in, '
              'which is the direction that would be hardest to notice.',
        );
      },
    );
  });

  group('the integrated loop over the real registrations', () {
    testWidgets('signing in lands on Home and leaves nothing of Login behind', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester);

      final AppRouter router = getIt<AppRouter>();
      final AuthBloc bloc = getIt<AuthBloc>();
      final AuthStatus seam = getIt<AuthStatus>();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);
      expect(bloc.state.isSignedIn, isFalse);
      expect(seam.isAuthenticated, isFalse);
      expect(
        router.stack.map((AutoRoutePage<Object?> page) => page.name),
        <String>[LoginRoute.name],
        reason: 'the entry route was guarded and never built',
      );
      expect(find.byType(TextField), findsNWidgets(2));

      await tester.enterText(
        find.byType(TextField).at(0),
        'david@evangelion.app',
      );
      await tester.enterText(find.byType(TextField).at(1), 'correct horse');
      await tester.pump();

      final Finder liveButton = find.byWidgetPredicate(
        (Widget w) => w is EvaButton && w.onPressed != null,
      );
      expect(
        tester.widget<EvaButton>(liveButton).onPressed,
        isNotNull,
        reason: 'the form is valid, so the button can be pressed',
      );
      expect(find.byType(EvaButton), findsNWidgets(3));

      await tester.tap(liveButton);

      for (int frame = 0; frame < 12; frame++) {
        if (find.byType(HomePage).evaluate().isNotEmpty) {
          break;
        }
        await tester.pump(EvaMotion.screen);
      }
      await tester.pump(EvaMotion.screen);
      await tester.pump(EvaMotion.screen);

      expect(
        bloc.state.isSignedIn,
        isTrue,
        reason:
            'the fixture is wrong if this is false — an assertion about the stack '
            'under a bloc that never signed in would prove nothing',
      );
      expect(
        seam.isAuthenticated,
        isTrue,
        reason:
            'a seam that cached its cold-launch answer still reports false here, and '
            'every reader is thrown back to /login after signing in successfully',
      );
      expect(find.byType(HomePage), findsOneWidget);

      expect(
        router.stack.map((AutoRoutePage<Object?> page) => page.name),
        <String>[DockShellRoute.name],
        reason:
            'the guard resumed the interrupted navigation and every other route came '
            'off the stack, so there is no way back to the form. **The root route is '
            'the dock shell**, and the home tab is inside it — so the stack names the '
            'shell and the tree carries the home page.',
      );
    });

    testWidgets(
      'signing in as a SERVANT lands on the portal, not on the shell',
      (WidgetTester tester) async {
        await pumpApp(tester);

        final AppRouter router = getIt<AppRouter>();
        final AuthBloc bloc = getIt<AuthBloc>();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(bloc.state.role, UserRole.kid, reason: 'the seed role');

        final Finder adminOption = find.text('ADMIN');
        await tester.ensureVisible(adminOption);
        await tester.tap(adminOption);
        await tester.pump();

        expect(
          bloc.state.role,
          UserRole.adminServant,
          reason: 'the picker put the choice on the form',
        );

        await tester.enterText(
          find.byType(TextField).at(0),
          'david@evangelion.app',
        );
        await tester.enterText(find.byType(TextField).at(1), 'correct horse');
        await tester.pump();

        final Finder liveButton = find.byWidgetPredicate(
          (Widget w) => w is EvaButton && w.onPressed != null,
        );
        await tester.tap(liveButton);

        for (int frame = 0; frame < 12; frame++) {
          if (router.currentPath == AppRoutes.servant) break;
          await tester.pump(EvaMotion.screen);
        }
        await tester.pump(EvaMotion.screen);
        await tester.pump(EvaMotion.screen);

        expect(
          bloc.state.isSignedIn,
          isTrue,
          reason: 'the fixture is wrong if not',
        );
        expect(
          bloc.state.session!.role,
          UserRole.adminServant,
          reason: 'the session carries the role the reader chose',
        );
        expect(
          router.currentPath,
          AppRoutes.servant,
          reason:
              'the landing is the ROLE\'s route — `landingRouteFor(session.role)` — '
              'and not the interrupted navigation\'s, which is the reader\'s shell '
              'for everybody',
        );
        expect(
          router.stack.map((AutoRoutePage<Object?> page) => page.name),
          <String>[ServantHomeRoute.name],
          reason:
              'and the stack is **one** route: the landing replaced the route the '
              'guard resumed, so there is no copy of the reader\'s shell underneath '
              'and the back arrow has nowhere to go.',
        );
      },
    );
  });
}

MaterialApp _materialAppIn(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp));
