import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/router/app_router.dart';
// The generated `*Route` classes, reached the same way `app_router.dart` reaches
// them: through the generated library, not through the six pages.
import 'package:evangelion/app/router/app_router.gr.dart';
import 'package:evangelion/app/router/auth_guard.dart';
import 'package:evangelion/app/router/role_guard.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/user_role.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/core/navigation/dock_tabs.dart';
import 'package:evangelion/core/navigation/role_access.dart';
import 'package:evangelion/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:evangelion/features/auth/presentation/pages/login_page.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/home/presentation/pages/home_page.dart';
import 'package:evangelion/features/servant/presentation/pages/schedule_reading_page.dart';
import 'package:evangelion/features/servant/presentation/pages/servant_home_page.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_harness.dart';
import '../../support/settings_harness.dart';

/// A signal nothing ever writes to.
///
/// Paired with a mutable [FakeAuthStatus] that is all these tests need: the
/// *stack* re-evaluation is driven by the listenable, and that is
/// `auth_guard_test.dart`'s subject.
final class _SilentAuthChanges extends ReevaluateListenable {}

/// A router over a [FakeAuthStatus].
///
/// Built directly rather than resolved from the locator, so a test can state what
/// the session is without touching the object graph. `AppRouter`'s registration
/// is exercised in `navigation_injection_test.dart`.
///
/// [roleAccess] is the third parameter, and it is **the portal's** answer to
/// "may this reader be offered this screen?". A suite that is not about the
/// portal gets a `kid` — which is refused every portal route, and is therefore
/// the right default for a suite that never goes there.
AppRouter routerFor(
  FakeAuthStatus status, {
  ReevaluateListenable? authChanges,
  RoleAccess? roleAccess,
}) => AppRouter(
  status,
  authChanges ?? _SilentAuthChanges(),
  roleAccess ?? testRoleAccess(),
);

void main() {
  setUp(resetServiceLocator);
  tearDown(resetServiceLocator);

  group('the route table', () {
    // THE SUBJECT OF THIS GROUP IS THE **ORDER**, not the contents.
    //
    // `AppRoutes`' values are pinned by `app_routes_test.dart` and every path
    // below is read off `AppRoutes` rather than re-spelled, so what is left is the
    // one thing a per-path assertion cannot see: that `*` is *last*.
    final AppRouter router = AppRouter(
      FakeAuthStatus(),
      _SilentAuthChanges(),
      testRoleAccess(),
    );
    late List<AutoRoute> routes;

    setUp(() {
      // Read the live getter, never a hand-written copy. A copy is a second source
      // of truth free to drift from the thing it describes — the exact failure
      // `app_routes_test.dart` documents for its own first draft.
      routes = router.routes;
    });

    test('the wildcard is last', () {
      // ONE ASSERTION, not two. This used to carry a second one — "and there is
      // exactly one of it", `where(path == fallback).length == 1` — which the
      // list above already implies: a duplicate entry would have to differ from
      // the expected list. A second check on the same fact is a second thing to
      // keep in step, and reading it as an independent guard overstates what the
      // suite can see.
      expect(
        routes.map((AutoRoute route) => route.path),
        <String>[
          AppRoutes.login,
          // **The dock shell**, and it owns the root path. Its three children —
          // home, communion and journey — are the real tabs, and their paths are
          // *relative* (auto_route rejects a child path that begins with a
          // slash), so they are asserted separately below.
          AppRoutes.home,
          AppRoutes.reading,
          AppRoutes.quiz,
          AppRoutes.settings,
          // **The portal's four**, and they are **root-level absolute paths** —
          // the hub is a page rather than an `AutoTabsRouter`, so it has no
          // children for a path to be relative to.
          AppRoutes.servant,
          AppRoutes.servantReport,
          AppRoutes.servantSchedule,
          AppRoutes.servantQuestions,
          // `*` last, always. Moving it to the front turns every path into `/` —
          // measured at 46 tests when it was tried.
          AppRoutes.fallback,
        ],
        reason:
            'declaration order IS match order; anything after `*` is '
            'unreachable',
      );
    });

    test('the shell has exactly three tabs, in the order DockTabs names', () {
      // The tab order is load-bearing — it is the order the dock's three real
      // slots switch in — and `DockTabs` is the pure-Dart holder both the shell
      // and the features read. So the two are pinned against each other here.
      final AutoRoute shell = routes.firstWhere(
        (AutoRoute route) => route.path == AppRoutes.home,
      );

      expect(
        shell.children!.map((AutoRoute route) => route.page.name),
        <String>[HomeRoute.name, CommunionRoute.name, JourneyRoute.name],
        reason: 'home, communion, journey — the redesign\'s three real tabs',
      );
      expect(
        shell.children!.map((AutoRoute route) => route.path),
        <String>[
          AppRoutes.homeTab,
          AppRoutes.communionTab,
          AppRoutes.journeyTab,
        ],
        reason:
            'the child paths are relative, and they are the absolute ones '
            'without the root\'s slash',
      );
      expect(DockTabs.home, 0);
      expect(DockTabs.communion, 1);
      expect(DockTabs.journey, 2);
    });

    test('the wildcard is a redirect to /, not a page', () {
      final RedirectRoute fallback = routes.last as RedirectRoute;

      expect(fallback.redirectTo, AppRoutes.home);
      // The wildcard carries auto_route's own "no builder" sentinel rather than a
      // null page, so the claim is made against the real page names instead of
      // against `null` — which would have been an assertion about the framework's
      // internals that could change without anything here breaking.
      expect(
        fallback.page.name,
        // **`isIn` and not `anyOf`.** `anyOf` takes a fixed number of
        // positional arguments — seven — so the eighth screen did not fit and
        // the file would have had to drop one route from the check to
        // compile. A list matcher has no such ceiling, and the shape of the
        // claim is unchanged: the wildcard's page is not any of the real
        // screens'.
        isNot(
          isIn(<String>[
            LoginRoute.name,
            // The shell, which is the root route now.
            DockShellRoute.name,
            ReadingRoute.name,
            QuizRoute.name,
            SettingsRoute.name,
            // And the three tabs, which are the shell's children.
            HomeRoute.name,
            CommunionRoute.name,
            JourneyRoute.name,
            // **And the portal's four**, for the same reason: the wildcard has
            // no page to build either, and a portal route that matched the
            // wildcard would be a route the reader could reach but the app
            // could not name.
            ServantHomeRoute.name,
            ServantReportRoute.name,
            ScheduleReadingRoute.name,
            QuestionAuthoringRoute.name,
          ]),
        ),
        reason: 'the bare asterisk has no page to build; it redirects',
      );
    });

    test('the real routes are pages, each named by AppRoutes', () {
      // Everything before the wildcard, not `take(6)`. The group above already
      // established that the wildcard is last, so "everything but the last
      // entry" is the same set without a second copy of the count — and a count
      // is what goes stale when a seventh screen is ever added.
      final List<AutoRoute> realRoutes = routes.sublist(0, routes.length - 1);

      expect(realRoutes.map((AutoRoute route) => route.page.name), <String>[
        LoginRoute.name,
        // **The dock shell**, which replaced the home screen as a *root* route.
        // `/` is still the home tab's URL — the shell's own path — so nothing a
        // reader can type has changed.
        DockShellRoute.name,
        ReadingRoute.name,
        QuizRoute.name,
        SettingsRoute.name,
        // **The portal's four**, in the order the route table lists them.
        ServantHomeRoute.name,
        ServantReportRoute.name,
        ScheduleReadingRoute.name,
        QuestionAuthoringRoute.name,
      ], reason: 'the locked screens, in route-table order');
    });

    test('only /login is unguarded', () {
      // Read as a map rather than "the first six minus one", so a guard removed
      // from a middle route fails here instead of shifting a count.
      final Map<String, int> guardCounts = <String, int>{
        for (final AutoRoute route in routes) route.path: route.guards.length,
      };

      expect(guardCounts[AppRoutes.login], 0, reason: 'the entry point');
      for (final String guarded in <String>[
        AppRoutes.home,
        AppRoutes.reading,
        AppRoutes.quiz,
        AppRoutes.settings,
      ]) {
        expect(guardCounts[guarded], 1, reason: '$guarded is behind the guard');
      }
      // **AND THE PORTAL'S FOUR CARRY **TWO** GUARDS EACH** — the auth gate and
      // the role gate. A portal route with one guard would be reachable by a
      // `kid`, and a portal route with three would be a gate that answers a
      // question nothing asks.
      for (final String guarded in <String>[
        AppRoutes.servant,
        AppRoutes.servantReport,
        AppRoutes.servantSchedule,
        AppRoutes.servantQuestions,
      ]) {
        expect(
          guardCounts[guarded],
          2,
          reason: '$guarded is behind the auth gate AND the role gate',
        );
      }
      expect(
        guardCounts[AppRoutes.fallback],
        0,
        reason:
            'unguarded on purpose: an unknown path redirects to /, which bounces '
            'through AuthGuard and lands on login when there is no session',
      );

      // **And the three tabs are guarded too**, even though their shell is
      // guarded as well. A guard removed from a child would leave the deep link
      // to that child unguarded if the shell's guard were ever moved, and the
      // cost of the belt is one line.
      final AutoRoute shell = routes.firstWhere(
        (AutoRoute route) => route.path == AppRoutes.home,
      );
      for (final AutoRoute child in shell.children!) {
        expect(
          child.guards.length,
          1,
          reason: 'the ${child.path} tab is behind the guard as well',
        );
      }
    });

    test('every guard reads the one session, not a snapshot of it', () {
      // `routes` is a getter, so a guard is built per read. If one of them
      // captured a *copy* of the session instead of the object, the two halves of
      // this test would disagree — and the symptom in the app would be "some
      // routes redirect and some do not", which is a miserable bug to diagnose.
      //
      // **AND THE `RoleGuard`s ARE FILTERED OUT RATHER THAN CAST.** The route
      // table now carries two kinds of guard, and the cast this used to do
      // would throw on the portal's four routes — which is the failure mode
      // this repository keeps recording: a check that stops matching because
      // the thing it checked grew a second kind. The claim is about the
      // **auth** guards, so the role guards are excluded explicitly and the
      // exclusion is asserted, so a route that grew a third kind of guard
      // would not slip through the filter unnoticed.
      final FakeAuthStatus status = FakeAuthStatus(authenticated: false);
      final AppRouter live = AppRouter(
        status,
        _SilentAuthChanges(),
        testRoleAccess(),
      );

      List<GuardDecision> decisionsOf(AppRouter subject) => subject.routes
          .expand((AutoRoute route) => route.guards)
          .whereType<AuthGuard>()
          .map((AuthGuard guard) => guard.decide())
          .toList();

      expect(decisionsOf(live), isNotEmpty);
      expect(decisionsOf(live).toSet(), <GuardDecision>{
        GuardDecision.redirectToLogin,
      }, reason: 'no session yet');

      status.authenticated = true;

      expect(decisionsOf(live).toSet(), <GuardDecision>{
        GuardDecision.allow,
      }, reason: 'flipping the shared session must flip every guard at once');

      // **AND THE ROLE GUARDS ARE THERE TOO**, one per portal route — so the
      // filter above is filtering something real rather than nothing.
      final List<AutoRouteGuard> roleGuards = live.routes
          .expand((AutoRoute route) => route.guards)
          .whereType<RoleGuard>()
          .toList();
      expect(roleGuards, hasLength(4), reason: 'the portal\'s four routes');
    });
  });

  group('matching, which is where the ORDER is observable', () {
    // The list-order assertion above is structural. These are the same claim
    // executed: auto_route's `RouteMatcher._match` walks `collection.routes` in
    // order, takes the first config that matches, and follows a `RedirectRoute`
    // by re-matching its target. So a `*` at the front turns EVERY match into a
    // redirect to `/`, and these assertions are what notice.
    final AppRouter router = AppRouter(
      FakeAuthStatus(),
      _SilentAuthChanges(),
      testRoleAccess(),
    );

    String? resolve(String rawPath) {
      final List<RouteMatch<dynamic>>? matches = router.matcher.match(rawPath);
      expect(matches, isNotNull, reason: 'nothing matched $rawPath at all');
      return matches!.last.path;
    }

    /// The **deepest** match for [rawPath] — the route the URL actually names.
    ///
    /// A **nested** route is matched as a parent *with children*, not as a flat
    /// list (`route_matcher.dart:83` — `match.copyWith(children: children)`),
    /// so `/communion` matches **one** entry — the shell, whose path is `/` — and
    /// the board's tab is inside it. The shell's own path is therefore the
    /// wrong thing to assert for a tab, and the **name** of the deepest match
    /// is the right one.
    RouteMatch<dynamic> deepest(String rawPath) {
      final List<RouteMatch<dynamic>>? matches = router.matcher.match(rawPath);
      expect(matches, isNotNull, reason: 'nothing matched $rawPath at all');
      RouteMatch<dynamic> match = matches!.last;
      while (match.children?.isNotEmpty ?? false) {
        match = match.children!.last;
      }
      return match;
    }

    // THE MUTATION THIS WHOLE GROUP EXISTS FOR, measured against the full suite:
    // moving `RedirectRoute(path: '*')` to the front of `AppRouter.routes` turns
    // **46 tests** red. Nothing throws, no log line appears, the list-order
    // assertion above is the only other thing that notices, and every path here
    // silently becomes `/`.
    //
    // ("nine", which is what the commit message claimed, was wrong in both
    // direction and magnitude; `app_routes.dart` carries the measured number too,
    // so the record is in the repository and not only in git history.)
    test('each of the real routes resolves to itself, not to /', () {
      expect(resolve(AppRoutes.login), AppRoutes.login);
      expect(resolve(AppRoutes.home), AppRoutes.home);
      expect(resolve(AppRoutes.reading), AppRoutes.reading);
      expect(resolve(AppRoutes.quiz), AppRoutes.quiz);
      expect(resolve(AppRoutes.settings), AppRoutes.settings);
      // **AND THE PORTAL'S FOUR**, which is the assertion the whole portal's
      // navigation rests on: a declared-but-unrouted path is swallowed by the
      // wildcard and resolves to `/` — the shape `landing_route.dart` records
      // for the pre-registration state, measured through the live matcher as
      // `name=HomeRoute, path=/, redirectedFrom=*`.
      expect(resolve(AppRoutes.servant), AppRoutes.servant);
      expect(resolve(AppRoutes.servantReport), AppRoutes.servantReport);
      expect(resolve(AppRoutes.servantSchedule), AppRoutes.servantSchedule);
      expect(resolve(AppRoutes.servantQuestions), AppRoutes.servantQuestions);
      //
      // This used to be a second test, "the wildcard does not swallow the six
      // real routes", which iterated the same six paths and made the same six
      // assertions. One of the two was always redundant, and reading them
      // together suggested two independent checks where there is one.
    });

    test('the two nested tabs resolve to the TAB, not to the shell', () {
      // **The shell's own path is `/`**, so "does not resolve to `/`" is not the
      // claim for a tab — the claim is that the URL names **the tab**, so the
      // board's deep link lands on the board and not on the home tab that
      // happens to share the shell.
      expect(deepest(AppRoutes.communion).name, CommunionRoute.name);
      expect(deepest(AppRoutes.journey).name, JourneyRoute.name);
      // And the shell's own URL is still the **home** tab, not the shell's
      // empty-path child.
      expect(deepest(AppRoutes.home).name, HomeRoute.name);
    });

    test('an unknown path resolves to / through the wildcard', () {
      expect(resolve('/not-a-route'), AppRoutes.home);
      expect(resolve('/deeply/nested/nonsense'), AppRoutes.home);
    });

    test('so does any single unmatched segment', () {
      // THE BEHAVIOURAL HALF OF THE WILDCARD CLAIM — it replaces a
      // literal-equality check on `AppRoutes.fallback` that stood in
      // `app_routes_test.dart`. That check read `'*'` is the only spelling auto_route
      // accepts, which is false: `'/*'` is accepted too. Measured side by side
      // through the executed matcher, the two spellings agree on **every** path
      // this app has:
      //
      //   | matcher input | `fallback = '*'` | `fallback = '/*'` |
      //   |---|---|---|
      //   | `/x`                | `/`  | `/`  |
      //   | `//`                | null | null |
      //   | `''`                | null | null |
      //   | `/not-a-route`      | `/`  | `/`  |
      //   | `/login/x`          | `/`  | `/`  |
      //   | `/deeply/nested/x`  | `/`  | `/`  |
      //   | `/LOGIN`            | `/`  | `/`  |
      //   | `*` (the literal)   | `/`  | null |
      //
      // So the coverage is pinned here by execution rather than by spelling, which
      // is the only form of the claim that is worth anything: `'*'` is chosen
      // because it is the form auto_route documents and because it leaves exactly
      // one declared path outside the slash-prefixed set, not because `'/*'` is
      // broken.
      expect(resolve('/x'), AppRoutes.home);
    });

    test('a path with no segments matches nothing at all', () {
      // The half of the same measurement that is NOT a pass, and which neither
      // spelling changes. `RouteMatcher.match` strips the leading separator and
      // then has no segments left, so both `''` and `'//'` come back `null` — the
      // wildcard does not cover them, because a `*` with nothing in front of it
      // never becomes a full match. Asserted so the table above is read as the
      // whole truth and not as the flattering part of it: `resolve()` cannot be
      // used here because it asserts a match exists.
      expect(
        router.matcher.match('//'),
        isNull,
        reason: 'an empty path is not a path the wildcard rescues',
      );
      expect(
        router.matcher.match(''),
        isNull,
        reason: 'nor is the empty string',
      );
    });
  });

  group('the global transition', () {
    test('is RouteType.custom over EvaMotion.goneSlide and the prototype\'s '
        '400ms', () {
      final RouteType type = AppRouter(
        FakeAuthStatus(),
        _SilentAuthChanges(),
        testRoleAccess(),
      ).defaultRouteType;

      expect(type, isA<CustomRouteType>());
      final CustomRouteType custom = type as CustomRouteType;
      // **The redesign's own builder, and the redesign's own duration.**
      // `eva/redesign.html:128` — `.route{…transition:transform .4s
      // var(--e-light),opacity .4s var(--e-light)}` — and the two poses the
      // builder plays are `gone-left` (`:129`) and `gone-right` (`:130`).
      expect(custom.transitionsBuilder, same(EvaMotion.goneSlide));
      expect(
        custom.duration,
        EvaMotion.routeTransition,
        reason:
            'the prototype\'s own 400ms (`eva/redesign.html:128`), and not a new '
            'constant for it — `EvaMotion.routeTransition` IS the duration, and '
            'two constants for one number is two things to keep in step',
      );
      // THE POP DIRECTION, WHICH IS THE ONE USERS FEEL MOST.
      //
      // `reverseTransitionDuration => routeType.reverseDuration ??
      // const Duration(milliseconds: 300)` — auto_route 11.2.0,
      // `auto_route_page.dart:231`, on `_CustomPageRouteTransitionMixin`, which
      // is the live path for `RouteType.custom`. So leaving `reverseDuration`
      // unset does not mean "same as the push": it means a literal `300` that
      // appears in no motion table in `03-design-system.md` §5.3, running on
      // every back navigation. Push would have been the §5.3 `screen` token and
      // pop would have been a framework default — the direction nobody looks at
      // in a design review is the one that ships.
      expect(
        custom.reverseDuration,
        EvaMotion.routeTransition,
        reason:
            'a back navigation must run the same token as the push, not '
            'auto_route\'s 300ms fallback',
      );
    });

    test("and it is not Material's default transition", () {
      // Without this, "it is custom" and "it happens to render the same" are
      // indistinguishable, and swapping in `RouteType.material()` would leave the
      // assertion above green.
      expect(
        AppRouter(
          FakeAuthStatus(),
          _SilentAuthChanges(),
          testRoleAccess(),
        ).defaultRouteType,
        isNot(const RouteType.material()),
      );
    });
  });

  group('landing', () {
    testWidgets('a cold launch without a session ends on the login route', (
      WidgetTester tester,
    ) async {
      final AppRouter router = routerFor(FakeAuthStatus(authenticated: false));
      addTearDown(router.dispose);

      await tester.pumpWidget(routerHost(router));
      await tester.pump();

      // The URL has already moved to /login after ONE frame, while the login page
      // itself has not been built yet — the guard's redirect resolves the route
      // synchronously and the page arrives with the next frame. Asserting the URL
      // before any pump would be asserting on a router nothing has told yet, and
      // waiting for the page first would be asserting the outcome twice.
      expect(router.currentPath, AppRoutes.login);

      await pumpUntilFound(tester, find.byType(LoginPage));
      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(HomePage), findsNothing);
    });

    testWidgets('but a cold DEEP PUSH of /login carries a null onResult', (
      WidgetTester tester,
    ) async {
      // THE TRAP `login_page.dart`'s doc comment used to describe wrongly. It said
      // the null case "is only reachable by someone rendering the page outside a
      // redirect". `/login` is the one route with no guard — a gate in front of it
      // would redirect to itself forever — so pushing it *through the app's own
      // route table* reaches the same page with no one to report back to. That is
      // a deep link, not someone hand-building a widget, and it is why the trap is
      // stated there rather than left to be rediscovered.
      //
      // Measured on this router: the push leaves the stack at
      // `[LoginRoute, LoginRoute]` — the redirect from `/` plus the one the push
      // asked for — with exactly one `LoginPage` in the tree and no `onResult`.
      final AppRouter router = routerFor(FakeAuthStatus(authenticated: false));
      addTearDown(router.dispose);

      await tester.pumpWidget(routerHost(router));
      await pumpUntilFound(tester, find.byType(LoginPage));

      unawaited(router.pushPath<void>(AppRoutes.login));
      // WAITING ON THE STACK, NOT ON A FINDER, and that is the whole reason this
      // test is written the way it is. The login page from the redirect is already
      // on screen, so `pumpUntilFound(find.byType(LoginPage))` returns on its
      // first check — which is how the first draft of this test passed
      // `onResult == null` against nothing at all, reading the *redirect's* page,
      // which has a callback. `AutoRoutePage.child` is the page the route will
      // build, so `stack.last.child is LoginPage` says "the pushed route's page
      // exists" without consulting the thing under test.
      List<AutoRoutePage<Object?>> stack = <AutoRoutePage<Object?>>[];
      for (int frame = 0; frame < 12; frame++) {
        await tester.pump(EvaMotion.screen);
        stack = router.stack;
        if (stack.length > 1 && stack.last.child is LoginPage) {
          break;
        }
      }

      expect(
        stack.map((AutoRoutePage<Object?> page) => page.name),
        <String>[LoginRoute.name, LoginRoute.name],
        reason: "the redirect's login route, and the one the deep link pushed",
      );
      expect(router.currentPath, AppRoutes.login);
      expect(
        (stack.last.child as LoginPage).onResult,
        isNull,
        reason:
            'nobody redirected this page, so there is no resolver to resume — and '
            'Phase 5\'s real screen has to survive that, because it is one call '
            'away from a deep link or a notification tap',
      );
      // And the trap is not merely "the callback is null". The page that HAS the
      // resumable callback is the one underneath, unreachable behind a screen the
      // reader cannot get past — which is what made this worth a test rather than
      // a doc note.
      expect(
        (stack.first.child as LoginPage).onResult,
        isNotNull,
        reason: 'the guard\'s login route is still waiting for its outcome',
      );
    });

    testWidgets('a cold launch with a session ends on the home route', (
      WidgetTester tester,
    ) async {
      final AppRouter router = routerFor(FakeAuthStatus());
      addTearDown(router.dispose);

      await tester.pumpWidget(routerHost(router));
      await pumpUntilFound(tester, find.byType(HomePage));

      expect(find.byType(HomePage), findsOneWidget);
      expect(find.byType(LoginPage), findsNothing);
      expect(router.currentPath, AppRoutes.home);
    });
  });

  // ## THE NEGATIVE CONTROL THE WHOLE ACCESS RULE RESTS ON
  //
  // The portal's hub carries **no** admin entry for a viewer servant, and the
  // dock shell carries no portal entry at all. Both are **decoration**: they
  // are about what the reader is *offered*, and the mechanism that keeps a
  // child out of the admin shell is the **guard refusing the navigation**.
  //
  // So this group asserts the refusal, in the **failing** direction — a `kid`
  // pushing `/servant` must land on the reader's own route and must **never
  // build the servant page** — and the same push as an `adminServant` must
  // land on `/servant`.
  //
  // **AND THE ROLE SEAM IS **ONE** OBJECT**, registered in the locator and
  // handed to the router, because the guard's answer and the hub's answer have
  // to come from the same seam. Two instances would be two answers to "may
  // this reader be offered this screen?" — which is the defect the seam
  // exists to prevent.
  group('the servant portal\'s access rule', () {
    /// The portal, mounted over a role the test controls.
    ///
    /// The seam is registered **first** and the same instance is handed to the
    /// router, so the guard and the hub cannot disagree.
    Future<AppRouter> pumpPortal(WidgetTester tester, UserRole role) async {
      final RoleAccess access = registerTestRoleAccess(
        LiveRoleAccess(() => role),
      );
      final AppRouter router = AppRouter(
        FakeAuthStatus(),
        ManualAuthChanges(),
        access,
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(routerHost(router));
      return router;
    }

    testWidgets('a kid is REFUSED /servant and lands on the reader\'s shell', (
      WidgetTester tester,
    ) async {
      final AppRouter router = await pumpPortal(tester, UserRole.kid);

      unawaited(router.pushPath<void>(AppRoutes.servant));
      await pumpUntilFound(tester, find.byType(HomePage));
      await pumpUntilGone(tester, find.byType(ServantHomePage));

      expect(
        find.byType(ServantHomePage),
        findsNothing,
        reason:
            'the hub was never built. The guard refuses the navigation, so the '
            'page is not constructed at all — which is the whole difference '
            'between a gate that refuses and a screen that merely hides an '
            'entry.',
      );
      expect(
        router.currentPath,
        AppRoutes.home,
        reason:
            'a refused navigation sends the reader to the landing route of their '
            'own role, and a kid\'s landing route is the reader\'s shell',
      );
    });

    testWidgets('and the same push as an admin servant lands on /servant', (
      WidgetTester tester,
    ) async {
      final AppRouter router = await pumpPortal(tester, UserRole.adminServant);

      unawaited(router.pushPath<void>(AppRoutes.servant));
      await pumpUntilFound(tester, find.byType(ServantHomePage));

      expect(find.byType(ServantHomePage), findsOneWidget);
      expect(router.currentPath, AppRoutes.servant);
    });

    testWidgets('and a VIEWER servant is refused the scheduling screen', (
      WidgetTester tester,
    ) async {
      final AppRouter router = await pumpPortal(tester, UserRole.viewerServant);

      unawaited(router.pushPath<void>(AppRoutes.servantSchedule));
      await pumpUntilFound(tester, find.byType(ServantHomePage));
      await pumpUntilGone(tester, find.byType(ScheduleReadingPage));

      expect(
        find.byType(ScheduleReadingPage),
        findsNothing,
        reason:
            'the scheduling form was never built. A viewer servant is refused the '
            'navigation, and the form is not constructed at all.',
      );
      expect(
        router.currentPath,
        AppRoutes.servant,
        reason:
            'and the refusal sends them to the landing route of their own role — '
            'the portal\'s hub, which is the only page they were ever going to '
            'be offered. A generic "go home" would have sent a servant out of '
            'the portal they were working in.',
      );
    });
  });

  // **THE `/result` GROUP THAT WAS HERE IS GONE, AND ITS REPLACEMENT IS A
  // COMMENT, NOT A WEAKER TEST.**
  //
  // The group asserted that a path-only push of `/result` **fails**, because
  // `ResultRoute` takes a required `result` and a bare path cannot build the
  // page. That was a true and useful invariant while `/result` was a route.
  //
  // **Phase 6 removed the route.** The result is a modal now
  // (`eva/redesign.html:718-727`), shown by the quiz over the quiz, and
  // `/result` is not a path any more — `AppRoutes` does not declare it and the
  // router's table does not carry it. So the invariant the group pinned is
  // gone, and so is the group: a test that asserted "pushing `/result` fails"
  // would now be asserting that a **string literal** fails to match, which is a
  // fact about a typo rather than about the app.
  //
  // What replaced it is the route table above: the expected list of root routes
  // has no result in it, and a route added to the table without a path of its
  // own would fail that list. And the *result* itself is covered where it now
  // lives — `test/features/quiz/presentation/widgets/result_sheet_test.dart`.

  group('the route observer `config()` installs', () {
    // ## WHY THIS GROUP IS HERE RATHER THAN A COMMENT ON THE OVERRIDE
    //
    // `AppRouter.config()` overrides `RootStackRouter.config()` only to install an
    // `AutoRouteObserver`, because the inherited default is `const []` and a missing
    // `NavigatorObserver` made every `AutoRouteAware` in the app a silent no-op.
    //
    // **The override is `navigatorObservers: () => [...?navigatorObservers?.call(),
    // AutoRouteObserver()]` — additive, not substitutive.** A `NavigatorObserver`
    // *sees* events, it does not own them, so replacing a caller's list would
    // silently un-subscribe whatever the caller installed. That reasoning is only
    // worth anything if it is executed, and the first version of this override was
    // `navigatorObservers: () => [AutoRouteObserver()]` — which would have been
    // exactly the bug, with the fix in the comment asserting the opposite.
    testWidgets('a caller-supplied observer is ADDED to, not substituted for', (
      WidgetTester tester,
    ) async {
      final AppRouter router = routerFor(FakeAuthStatus());
      addTearDown(router.dispose);

      // The caller's own observer, so "added" and "replaced" are distinguishable by
      // identity rather than only by the doc.
      final _MarkerObserver supplied = _MarkerObserver();

      await tester.pumpWidget(
        _hostWithObservers(router, <NavigatorObserver>[supplied]),
      );
      await pumpUntilFound(tester, find.byType(LoginPage));

      final List<NavigatorObserver> installed = _installedObservers(tester);

      expect(
        installed,
        contains(supplied),
        reason:
            'the caller installed this one, and a substitution would have silently '
            'un-subscribed it — which is the whole reason the override spreads '
            'rather than replaces',
      );
      expect(
        installed.whereType<AutoRouteObserver>(),
        hasLength(1),
        reason:
            'and the router still installs its own, because the override is additive '
            'rather than a choice between the two',
      );
    });

    testWidgets('and the caller\'s comes FIRST, the router\'s own last', (
      WidgetTester tester,
    ) async {
      // The order is not load-bearing for correctness — a `NavigatorObserver` list is
      // dispatched to in order and two observers that both only *observe* cannot
      // interfere. It is asserted because `...?a` followed by `b` versus `b` followed
      // by `...?a` is a reordering no behavioural test in this suite would notice, and
      // a diff is not a gate.
      final AppRouter router = routerFor(FakeAuthStatus());
      addTearDown(router.dispose);
      final _MarkerObserver supplied = _MarkerObserver();

      await tester.pumpWidget(
        _hostWithObservers(router, <NavigatorObserver>[supplied]),
      );
      await pumpUntilFound(tester, find.byType(LoginPage));

      final List<NavigatorObserver> installed = _installedObservers(tester);

      expect(installed.indexOf(supplied), lessThan(installed.length - 1));
      expect(installed.last, isA<AutoRouteObserver>());
    });
  });

  group('disposal', () {
    test('disposing the router disposes the auth signal it owns', () {
      // The reason `AppRouter.dispose` exists. `ReevaluateListenable` is a
      // `ChangeNotifier`, and the one `MaterialApp.router` is handed is not owned
      // by anything the framework tears down: `RouterConfig` does not dispose it,
      // and `Router`'s teardown knows nothing about it. Phase 5's signal wraps an
      // `AuthBloc` subscription, so an undisposed one is a live stream feeding a
      // dead delegate.
      final _SilentAuthChanges changes = _SilentAuthChanges();
      final AppRouter router = AppRouter(
        FakeAuthStatus(),
        changes,
        testRoleAccess(),
      );

      router.dispose();

      expect(
        changes.notifyListeners,
        throwsA(isA<FlutterError>()),
        reason: 'ChangeNotifier throws once disposed — that is the signal',
      );
    });
  });
}

/// A `MaterialApp.router` over [router]'s `config()`, with [observers] passed in.
///
/// `routerHost` in `app_harness.dart` is the app's real shell and deliberately does
/// **not** take observers — production calls it with only `reevaluateListenable`,
/// and that is the default arm this group is *not* about. This is the same shell with
/// the second argument a future caller might use, so the override's **additive** arm
/// has something to be additive to.
///
/// Duplicated rather than parameterised for one call site: `routerHost`'s own doc
/// records that the app's shell is not this suite's to reshape, and a parameter
/// defaulted to `const []` is a parameter nobody sets — which is the same
/// argument-as-burden `GlassSurface.seam`'s doc records against the two sentinel
/// spellings it refused, and which the deleted `TodayReadingPanel`'s named
/// constructors recorded before it (Phase 5.2 removed the panel with the preview;
/// the argument is the project's, not the widget's).
Widget _hostWithObservers(AppRouter router, List<NavigatorObserver> observers) {
  if (!getIt.isRegistered<AuthBloc>()) {
    registerTestAuthBloc();
  }
  if (!getIt.isRegistered<HomeBloc>()) {
    registerTestHomeBloc();
  }
  // **The settings registration, for `routerHost`'s reason.** Phase 7's ritual
  // put the reader's preferences on `/` — the selah's length and the haptics
  // switch — and `HomePage` reads them through `SettingsScope.of`, whose
  // locator fallback throws a `StateError` out of `build` when no handle is
  // registered. This host is a **sibling** of `routerHost` and not the host
  // itself, so it needs the registration of its own.
  if (!getIt.isRegistered<SettingsCubit>()) {
    settingsHarness(loadImmediately: false);
  }
  return NeuralMotionScope(
    child: MaterialApp.router(
      routerConfig: router.config(
        reevaluateListenable: router.authChanges,
        navigatorObservers: () => observers,
      ),
      theme: EvaThemeLight.theme,
      darkTheme: EvaThemeDark.theme,
      themeMode: ThemeMode.dark,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
    ),
  );
}

/// A `NavigatorObserver` that is identifiable by identity and does nothing.
///
/// An `AutoRouterObserver` would have been the obvious choice and it would have made
/// the assertion unfalsifiable: `contains(someAutoRouteObserver)` is true whichever
/// of the two installed entries is *which*. A private subclass nothing else
/// instantiates is the only way to ask "is **this** one still installed".
final class _MarkerObserver extends NavigatorObserver {}

/// The `NavigatorObserver` list the mounted tree actually has.
///
/// Read off the live `RouterScope` rather than off `RouterConfig`: the builder is
/// called when the delegate builds its navigator, so nothing before the mount can say
/// what the router composed — which is why the first version of this assertion was
/// `expect(config, isNotNull)` and proved nothing at all.
List<NavigatorObserver> _installedObservers(WidgetTester tester) => tester
    .widgetList<RouterScope>(find.byType(RouterScope))
    .first
    .navigatorObservers;
