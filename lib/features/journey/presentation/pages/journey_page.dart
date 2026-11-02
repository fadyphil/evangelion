import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/core/navigation/dock_tabs.dart';
import 'package:evangelion/features/journey/domain/journey_rings.dart';
import 'package:evangelion/features/journey/domain/medal.dart';
import 'package:evangelion/features/journey/domain/medal_repository.dart';
import 'package:evangelion/features/journey/presentation/bloc/journey_cubit.dart';
import 'package:evangelion/features/journey/presentation/journey_colours.dart';
import 'package:evangelion/features/journey/presentation/journey_l10n.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_account_rows.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_app_bar.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_hero_number.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_identity.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_medals_strip.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_orb.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_rings_row.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_section_labels.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_sky_line.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// `/journey` — the reader's own journey.
///
/// The **profile**, which ADR-0001 cut for want of an endpoint and ADR-0022
/// restored; the redesign calls it "Journey" (`eva/redesign.html:933`) and makes
/// it a **dock tab** (`:707`). **Phase 6 built the dock**, so this screen is
/// **the third tab** — reached from the dock's fifth slot, and from the
/// journey's own app-bar controls.
///
/// ## TWO DIVERGENCES THE REVIEW ASKED FOR AND THIS PAGE CARRIES
///
/// **THE APP BAR SCROLLS WITH THE COLUMN, AND THE PROTOTYPE'S DOES NOT.** The
/// prototype's `.appbar` sits **outside** its `.scroll` (`:576-583` is a sibling
/// of `:584`'s scroll wrapper), so its title and its two buttons are pinned
/// while the column moves under them. This page's app bar is **inside** the
/// scroll, because the scaffold owns the scroll and the app bar is a child of
/// the column. **This is a Phase-6 question, not a Phase-5.6 one** — the dock
/// changes what "pinned" means, and a fixed bar above a dock is a different
/// composition — so it is recorded here rather than solved here.
///
/// **AND THE RE-READ SHOWS THE LOADING ARM.** [JourneyCubit.load] emits
/// `loading` before it asks, so a reader coming back from the board sees the
/// spinner for the length of the reads instead of the column they left. The
/// journey's own retry control behaves the same way, so the two agree; and
/// keeping the stale figures on screen while the re-read is in flight would
/// mean the screen shows two answers at once. It is a visible cost of the
/// re-read and it is named here so nobody discovers it as a surprise.
///
/// ## THE COLUMN, IN THE PROTOTYPE'S ORDER
///
/// `eva/redesign.html:584-609`:
///
/// | the prototype's element | the widget that draws it |
/// | --- | --- |
/// | `.jorb` (`:586`) | [JourneyOrb] — the seal at **74** |
/// | `.jname` (`:587`) | [JourneyReaderName] — the reader's own name |
/// | `.jrole` (`:588`) | [JourneyRoleLine] — the transcribed role line |
/// | `.hero-num` (`:589`) + the sub-line (`:590`) | [JourneyHeroNumber] — the real streak and the copy |
/// | `.rings` (`:591-595`) | [JourneyRingsRow] — three derived rings |
/// | the sky line (`:596`) | [JourneySkyLine] — the lit stars and the completed books |
/// | `.car-label` (`:597`) + `.medals` (`:598-603`) | [JourneyMedalsLabel] + [JourneyMedalsStrip] |
/// | `.car-label` (`:604`) | [JourneyAccountLabel] |
/// | the four `.srow`s (`:605-608`) | [JourneyAccountRows] |
///
/// ## AND WHAT IS **REAL** AND WHAT IS THE PROTOTYPE'S
///
/// | the figure | here |
/// | --- | --- |
/// | the name (`:587`) | the reader's own session |
/// | the hero number (`:589`) | `GET /streak/summary`'s `current_streak` |
/// | the rings (`:592-594`) | derived from `GET /streak`'s history |
/// | the lit stars (`:596`) | `SkyRepository.count()` |
/// | the completed books (`:596`) | a **proxy**, derived from the history |
/// | the medals (`:597-603`) | a **stub** behind a port — ADR-0022's fiction |
/// | the role line (`:588`) | transcribed copy, and the "level 7" is a literal |
///
/// ## AND THE COLUMN'S OWN SPACING IS THE PROTOTYPE'S
///
/// `:157` is `.scroll{flex:1;overflow-y:auto;scrollbar-width:none;padding:6px
/// 14px 118px}`, and the three numbers in it are all this page's:
///
/// | the prototype's | where it lands here |
/// | --- | --- |
/// | the scroll's **6px** top padding | [kScrollTopPadding] — the space between the app bar and the orb |
/// | the scroll's **14px** gutter | the column's own horizontal padding, below |
/// | the scroll's **118px** bottom padding | [kBottomClearance], with the medals strip's own 12 |
///
/// The **orb's** own `margin:10px auto 12px` (`:392`) and the **rings row's**
/// own `margin:20px 0 8px` (`:401`) belong to the widgets that draw those
/// elements — `JourneyOrb` and `JourneyRingsRow` — for the reason
/// `JourneyRoleLine`'s doc gives.
@RoutePage()
class JourneyPage extends StatelessWidget {
  /// Creates the journey page.
  ///
  /// [cubit] allows constructor injection for testing without configuring the
  /// locator.
  const JourneyPage({super.key, this.cubit});

  /// The cubit to render, or null to resolve from DI.
  final JourneyCubit? cubit;

  /// The scroll's own top padding — `eva/redesign.html:157`'s `6px`.
  ///
  /// **The prototype's own space between the app bar and the first thing in
  /// the column.** `:157` is `padding:6px 14px 118px`, and the 6 is the half
  /// of the prototype's 16px of space above the orb that the orb's own
  /// `margin:10px auto 12px` (`:392`) does not account for.
  static const double kScrollTopPadding = 6;

  /// The scroll's own horizontal gutter — `eva/redesign.html:157`'s `14px`.
  static const double kScrollGutter = 14;

  /// What is under the column: the medals strip's own `12px` (`:410`) and the
  /// scroll's `118px` (`:157`), which is the prototype's clearance for its
  /// dock.
  ///
  /// **The dock exists now** — Phase 6 built it, and it is 78px tall
  /// (`eva/redesign.html:208`) — and the clearance is still **118**, because
  /// the prototype's number is the prototype's number: it is the *scroll's
  /// padding*, not the dock's height. The dock is 78 of those 118; the other
  /// 40 is the space the design leaves between the last row and the dock's
  /// top edge. `/` ships the same number for the same reason —
  /// `HomePage.kBottomClearance`.
  static const double kBottomClearance = 130;

  @override
  Widget build(BuildContext context) {
    final JourneyCubit? passed = cubit;
    final JourneyCubit resolved = passed ?? getIt<JourneyCubit>();

    return EvaTabTickerGate(
      // **The journey's own tab index**, from the one place the indices are
      // published. The gate mutes this tab's tickers while the reader is on
      // another one — the mechanism is `test/ticker_census_test.dart`'s.
      tabIndex: DockTabs.journey,
      child: BlocProvider<JourneyCubit>.value(
        value: resolved,
        child: const _JourneyBody(),
      ),
    );
  }
}

class _JourneyBody extends StatefulWidget {
  const _JourneyBody();

  @override
  State<_JourneyBody> createState() => _JourneyBodyState();
}

class _JourneyBodyState extends State<_JourneyBody> implements AutoRouteAware {
  /// Whether the reads have been asked for.
  ///
  /// **`didChangeDependencies` and not `initState`**, for `CommunionPage`'s
  /// reason: the cubit is read from the context, and the context is not
  /// readable from `initState`.
  bool _loaded = false;

  /// The observer this state subscribed to, so [dispose] can unsubscribe and a
  /// replaced observer cannot go on holding a dead `State`.
  ///
  /// **The same field `/` keeps**, for the same reason — see
  /// `home_page.dart`'s `_HomeBodyState`.
  AutoRouteObserver? _observer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subscribeToRoute();
    if (_loaded) return;
    _loaded = true;
    _load();
  }

  @override
  void dispose() {
    _observer?.unsubscribe(this);
    super.dispose();
  }

  /// Subscribes to the router's [AutoRouteObserver], if this page is under one.
  ///
  /// **The mechanism `/` uses**, copied rather than invented: the lookup is
  /// `findAncestorWidgetOfExactType<RouterScope>()`, which returns `null`
  /// instead of throwing when there is no router — and "no router, no
  /// re-entry" is the right behaviour for a page mounted bare in a widget
  /// test. `home_page.dart`'s doc says why the `AutoRouteAwareStateMixin`
  /// spelling cannot be used here.
  void _subscribeToRoute() {
    final RouterScope? scope = context
        .findAncestorWidgetOfExactType<RouterScope>();
    if (scope == null) {
      return;
    }
    final AutoRouteObserver? observer = scope
        .firstObserverOfType<AutoRouteObserver>();
    if (observer == null || identical(observer, _observer)) {
      return;
    }
    // **No shell, no re-entry trigger to wire.** See [_watchedRouteData].
    final RouteData<dynamic>? watched = _watchedRouteData;
    if (watched == null) {
      return;
    }
    _observer?.unsubscribe(this);
    _observer = observer;
    observer.subscribe(this, watched);
  }

  /// The route data this page subscribes under — the **SHELL's**, not this
  /// tab's.
  ///
  /// **A tab is never popped**, so this tab's own route data would never
  /// produce a `didPopNext` — and the re-read (this screen's own re-entry
  /// trigger) would die silently. The shell **is** popped, and it is popped
  /// exactly when the screen pushed over it is popped and the tab underneath is
  /// showing again. And auto_route's observer hands `didPopNext` to the
  /// **previous** route's subscribers
  /// (`auto_route_observer.dart:168`), so the **shell's** route data is the one
  /// to subscribe under.
  ///
  /// **`null` when there is no shell above this page** — a page mounted bare in
  /// a widget test, or under a router that is not the dock shell. And that is
  /// the honest answer rather than a fallback: `context.routeData` **throws**
  /// without a `RouteDataScope`, and a tree with no shell has no re-entry
  /// trigger to wire anyway.
  RouteData<dynamic>? get _watchedRouteData =>
      TabsRouterScope.of(context)?.controller.routeData;

  /// Reads everything the screen draws.
  ///
  /// **Fire-and-forget, and `unawaited` says so** — AGENT_CONTEXT §4's rule
  /// against a bare dropped future. The reads are the cubit's own; this page
  /// watches the state and not the future.
  void _load() {
    unawaited(context.read<JourneyCubit>().load());
  }

  /// Switches to the board tab.
  ///
  /// **The tabs router, looked up without throwing.** `TabsRouterScope.of`
  /// returns `null` when there is no tabs router above — a page mounted bare in
  /// a widget test — and `AutoTabsRouter.of` **asserts** in that case, which
  /// would take the whole tree down on a tap. So the nullable lookup is the
  /// one, and "there is no dock, so there is no board tab" is the honest
  /// answer rather than a crash.
  ///
  /// The board is reachable from the dock in the app in any case (slot 3), so
  /// this is a convenience entrance rather than the only one.
  void _openBoard(BuildContext context) {
    TabsRouterScope.of(context)?.controller.setActiveIndex(DockTabs.communion);
  }

  /// The route underneath was popped and this one is showing again.
  ///
  /// ## THE RE-ENTRY TRIGGER, AND WHY THE JOURNEY HAS ONE
  ///
  /// `/` re-reads on re-entry for exactly this reason, and the reason is
  /// written down in `home_page.dart`: "the reader finishes a reflection on
  /// `/quiz`, comes back, and the chip and the cards still show first-landing
  /// values."
  ///
  /// **The journey's own destinations are `/communion` and `/settings`**, and
  /// neither of them changes any of the four figures this screen draws — the
  /// streak, the rings, the lit stars and the medals are the reader's own, and
  /// the board does not move them. **So the journey's own re-entry is
  /// harmless today.** It is re-read anyway, and the reason is that
  /// "harmless today" is a property of two screens that this screen does not
  /// own: the moment either of them can reach a reading, the figures this
  /// screen shows can change while the reader is away, and the reader would
  /// be told the old ones.
  ///
  /// **The mechanism is the house's, and it is not invented.** `AppRouter`
  /// installs an `AutoRouteObserver` (`app_router.dart`'s doc says what
  /// happens without one), and `/` subscribes to it through
  /// [AutoRouteAware]'s [didPopNext]. `/communion` does **not** re-read on
  /// re-entry — it loads once per `State` — and the board is a screen whose
  /// data is the cohort's, which the reader cannot change by looking at it.
  ///
  /// **And the re-read shows the loading arm**, because `JourneyCubit.load`
  /// emits `loading` before it asks — the same thing the retry control does,
  /// and the reader sees the figures arrive rather than silently changing
  /// under their eyes.
  @override
  void didPopNext() {
    _load();
  }

  // --- the rest of `AutoRouteAware`, and why each is empty -------------------
  //
  // auto_route 11 declares these **without** default bodies, so
  // `implements AutoRouteAware` requires all six. Only [didPopNext] means
  // anything to this page:
  //
  // | callback | what it means | why it is empty here |
  // | --- | --- | --- |
  // | `didPush` / `didPushNext` | the journey arrived, then was covered | arriving is [didChangeDependencies]'s job and covering is not an event this screen reacts to |
  // | `didPop` | *this* route was popped off | the page is going away; [dispose] runs and the subscription is dropped |
  // | `didInitTabRoute` / `didChangeTabRoute` | a tab router changed tab | there is no `AutoTabsRouter` in the app's eight screens |
  //
  // Written out rather than left unimplemented, for `home_page.dart`'s reason:
  // an unimplemented one is a compile error today and a silent no-op the
  // moment auto_route gives it a body.

  @override
  void didPush() {}

  @override
  void didPushNext() {}

  @override
  void didPop() {}

  @override
  void didInitTabRoute(TabPageRoute? previousRoute) {}

  @override
  void didChangeTabRoute(TabPageRoute previousRoute) {}

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JourneyCubit, JourneyState>(
      builder: (BuildContext context, JourneyState state) {
        return NeuralScaffold(
          // **The journey IS the profile, and the orbs it once had are gone.**
          // The old design gave the profile its own orb group — kept in the
          // design system since Phase 2, when the profile was cut and the group
          // was kept for index alignment — and this screen was the one that
          // would have brought it back on screen.
          //
          // **The redesign has no counterpart for it.** It draws ONE canvas and
          // ONE shader for every screen (`eva/redesign.html:46`) and no orbs at
          // all, and the only hue it animates is the global, forward cycle the
          // Multichrome-melt switch turns on (`eva/redesign.html:893`). The
          // journey's ambient is now the same aurora as every other screen's,
          // and the ambient no longer takes a `variant:` at all.
          scrollable: true,
          // **The prototype's `.scroll` owns the gutter** — `:157` is `6px 14px
          // 118px` — and the scaffold's own padding would be a second one.
          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              JourneyAppBar(
                // **The board is a TAB, so this switches tabs — and it must not
                // push a path.** The board is the shell's second child, so a
                // `pushPath('/communion')` would push a **second shell** with
                // the board tab active, and the app would carry two docks.
                //
                // The prototype does the same thing with a different mechanism:
                // `el('rowBoard').onclick = () => { boardEntry = 'push';
                // push('board'); }` (`:1284`) pushes the board over the journey
                // — and its own dock slot does `tab('board')` (`:1280`). The
                // client has one board and one place to show it, so both
                // entrances are the tab switch.
                onOpenBoard: () => _openBoard(context),
                onOpenSettings: () =>
                    context.router.pushPath(AppRoutes.settings),
              ),
              Padding(
                // **The scroll's own padding** — `:157`'s `6px 14px 118px`,
                // with the 118 below as [JourneyPage.kBottomClearance]. The 6
                // is the space between the app bar and the orb, and the 14 is
                // the gutter.
                padding: const EdgeInsets.fromLTRB(
                  JourneyPage.kScrollGutter,
                  JourneyPage.kScrollTopPadding,
                  JourneyPage.kScrollGutter,
                  0,
                ),
                child: _content(context, state),
              ),
              // **The bottom clearance, and it is the dock's.** `:157`'s 118px is
              // the space the redesign's dock occupies, and the dock is here.
              // `/` already ships the same deal — `HomePage.kBottomClearance` —
              // and the divergence is recorded there; this is the same number
              // for the same reason. See [JourneyPage.kBottomClearance].
              const SizedBox(height: JourneyPage.kBottomClearance),
            ],
          ),
        );
      },
    );
  }

  Widget _content(
    BuildContext context,
    JourneyState state,
  ) => switch (state.status) {
    JourneyStatus.failed => ErrorView(
      message: state.failure?.message ?? '',
      onRetry: () => context.read<JourneyCubit>().retry(),
      // The journey's **own** retry key, and not `/reading`'s: `homeRetry`,
      // `quizRetry`, `readingRetry`, `settingsRetry` and `leaderboardRetry`
      // are five separate keys, and the repository namespaces `retry` per
      // screen on purpose. This screen borrowing the board's copy was the
      // coupling the rule exists to remove, and the journey has a key of its
      // own now.
      retryLabel: context.l10n.journeyRetry,
      // **`isArabicArm` and not `languageCode == 'ar'`.** The repository's
      // canonical arm test is a **prefix** test — `l10n.dart`'s own doc says
      // "so that `ar_EG` … cannot silently fall through to the Latin face" —
      // and this file was spelling the rule a second time, by hand.
      retryFamily: context.l10n.isArabicArm
          ? EvaTypography.arabicFamily
          : EvaTypography.uiFamily,
    ),
    JourneyStatus.loading => _skeleton(context.l10n),
    JourneyStatus.ready => _ready(context, state),
  };

  /// The wait, drawn as the journey that is coming.
  ///
  /// **This arm used to be a spinner**, and the page's own doc calls the re-read
  /// a visible cost. The skeleton does not remove the cost, but it stops the
  /// screen from collapsing to a ring: the orb, the reader's name, the role
  /// line, the streak's numeral, the three rings, the sky line, the medals
  /// shelf and the account rows all hold the boxes their answers will fill, at
  /// the constants those widgets publish.
  Widget _skeleton(AppLocalizations strings) => EvaSkeleton(
    label: strings.journeyLoading,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // `JourneyOrb` — 74px, with its 10/12 padding.
        const Padding(
          padding: EdgeInsets.only(
            top: JourneyOrb.gapAbove,
            bottom: JourneyOrb.gapBelow,
          ),
          child: Center(child: EvaBoneCircle(size: JourneyOrb.size)),
        ),
        // `JourneyReaderName`'s 22px face, then `JourneyRoleLine`'s 10.5px
        // caption and its 4/14 padding.
        const Center(child: EvaBoneLine(width: 152, height: 18)),
        const SizedBox(height: JourneyRoleLine.gapAbove),
        const Center(child: EvaBoneLine(width: 112, height: 9)),
        const SizedBox(height: JourneyRoleLine.gapBelow),
        // `JourneyHeroNumber` — a 64px serif numeral over its mono caption.
        const Padding(
          padding: EdgeInsets.only(
            top: JourneyHeroNumber.gapAbove,
            bottom: JourneyHeroNumber.gapBelow,
          ),
          child: Center(
            child: EvaBoneLine(
              width: 72,
              height: JourneyHeroNumber.size * 0.72,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(child: EvaBoneLine(width: 126, height: 9)),
        // `JourneyRingsRow` — three 64px rings, their value and their label,
        // with its own 20/8 box and 26px gap.
        Padding(
          padding: const EdgeInsets.only(
            top: JourneyRingsRow.gapAbove,
            bottom: JourneyRingsRow.gapBelow,
          ),
          child: Row(
            children: <Widget>[
              for (int ring = 0; ring < _skeletonRings; ring++) ...<Widget>[
                if (ring > 0) const SizedBox(width: JourneyRingsRow.gap),
                const Expanded(child: _RingBone()),
              ],
            ],
          ),
        ),
        // `JourneySkyLine` — `padding-top: 4px`.
        const Padding(
          padding: EdgeInsets.only(top: JourneySkyLine.gapAbove),
          child: Center(child: EvaBoneLine(width: 148, height: 9)),
        ),
        // `JourneyMedalsLabel` — `margin: 24px 18px 10px`.
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 24, 18, 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              EvaBoneLine(width: 64, height: 9),
              EvaBoneLine(width: 34, height: 9),
            ],
          ),
        ),
        // The shelf's own box and medal size, with two medals on it.
        SizedBox(
          height: JourneyMedalsStrip.stripHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              JourneyMedalsStrip.paddingHorizontal,
              JourneyMedalsStrip.paddingTop,
              JourneyMedalsStrip.paddingHorizontal,
              JourneyMedalsStrip.paddingBottom,
            ),
            itemCount: _skeletonMedals,
            separatorBuilder: (BuildContext context, int _) =>
                const SizedBox(width: JourneyMedalsStrip.gap),
            itemBuilder: (BuildContext context, int _) => const EvaBoneBlock(
              width: JourneyMedalsStrip.medalSize,
              height: JourneyMedalsStrip.medalSize,
            ),
          ),
        ),
        // `JourneyAccountLabel` — `margin: 20px 18px 10px`.
        const Padding(
          padding: EdgeInsets.fromLTRB(18, 20, 18, 10),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: EvaBoneLine(width: 72, height: 9),
          ),
        ),
        for (int row = 0; row < _skeletonAccountRows; row++)
          const _AccountRowBone(),
      ],
    ),
  );

  static const int _skeletonRings = 3;

  static const int _skeletonMedals = 2;

  static const int _skeletonAccountRows = 4;

  /// The column, when every read has answered.
  Widget _ready(BuildContext context, JourneyState state) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;
    // **The three `!`s are provably non-null, and the reason is the cubit's
    // one ready emit.** `JourneyCubit.load` reads all five, and the state it
    // emits with `status: JourneyStatus.ready` carries all three of these
    // (`:191-211` of `journey_cubit.dart`): the rings are derived from the
    // history the load answered, the shelf is the medal port's answer, and
    // the summary is `GET /streak/summary`'s answer. The `ready` status is
    // only ever emitted with all three set, and it is only ever emitted
    // after a load that answered — a load that failed emits `failed`
    // instead, and this method is not reached from that arm.
    final JourneyRings rings = state.rings!;
    final MedalShelf shelf = state.shelf!;
    final StreakSummary summary = state.summary!;

    // The three strokes, in the prototype's order: teal, magenta, blue (`:592`,
    // `:593`, `:594`). **The magenta is the token** — `EvaColors.bloom` is the
    // prototype's hue exactly — and the other two are the transcription table's.
    final List<Color> strokes = journeyRingStrokes(colors);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        JourneyOrb(
          // **The reader's own monogram**, and the mapper's unknown-initials
          // mark when the session could not be read. The prototype's orb holds a
          // literal `M` (`:586`).
          monogram: state.session?.initials ?? '?',
          // The orb's accessible name is the **reader's**, not the app's —
          // `SealMonogram`'s default label is the wordmark, and a face that
          // announces "Evangelion" is worse than no face.
          semanticLabel: state.session?.displayName ?? '',
        ),
        JourneyReaderName(name: state.session?.displayName ?? ''),
        const JourneyRoleLine(),
        JourneyHeroNumber(streak: summary.currentStreak),
        JourneyRingsRow(
          rings: <JourneyRing>[
            // **Ring 1, "verses".** The label is the prototype's and the
            // quantity is a scheduled-day completion ratio — the backend counts
            // questions, not verses. See `journey_rings.dart`.
            JourneyRing(
              label: strings.journeyRingVerses,
              value: journeyPercent(strings, rings.completion),
              fraction: rings.completion,
              stroke: strokes[0],
            ),
            // **Ring 2, "quizzes"** — a bare count, and the one ring whose arc
            // measures something else. The number is the count; the arc is the
            // share of the scheduled questions that were answered, because a
            // count has no denominator of its own. See `journey_rings.dart`.
            JourneyRing(
              label: strings.journeyRingQuizzes,
              value: strings.digits(rings.answered),
              fraction: rings.answeredShare,
              stroke: strokes[1],
            ),
            // **Ring 3, "accuracy".**
            JourneyRing(
              label: strings.journeyRingAccuracy,
              value: journeyPercent(strings, rings.accuracy),
              fraction: rings.accuracy,
              stroke: strokes[2],
            ),
          ],
        ),
        JourneySkyLine(
          stars: state.starsLit,
          constellations: state.constellations,
        ),
        JourneyMedalsLabel(earned: shelf.earned.length, total: shelf.total),
        // **An empty shelf is an answer, and it gets a sentence.** The strip
        // used to render a 120px band of nothing, which reads as a rendering
        // fault rather than as "no medals yet" — and the reader cannot tell
        // whether the cohort is new or the app is broken.
        if (shelf.earned.isEmpty)
          // **The strip's height is a floor, not a cap.** At 1.22× on a 320px
          // screen the two-line explanation is taller than the 120px band the
          // medals would occupy, and a `SizedBox` would overflow it — measured
          // at 110px before this became a `ConstrainedBox`.
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: JourneyMedalsStrip.stripHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: JourneyMedalsStrip.paddingHorizontal,
              ),
              child: Center(
                child: StateView(
                  tone: StateViewTone.quiet,
                  icon: Icons.workspace_premium_outlined,
                  title: strings.journeyMedalsEmptyTitle,
                  message: strings.journeyMedalsEmptyMessage,
                  compact: true,
                ),
              ),
            ),
          )
        else
          JourneyMedalsStrip(
            tiles: <JourneyMedalTile>[
              for (final Medal medal in shelf.earned)
                JourneyMedalTile(
                  // The name is an **ARB key**, and the emblem and the wash are the
                  // domain enum's own fields — so the medal's identity has one
                  // home and the copy has another, and neither is a second table.
                  label: medal.label(strings),
                  emblem: medal.emblem,
                  bloom: medal.bloom,
                ),
            ],
          ),
        const JourneyAccountLabel(),
        JourneyAccountRows(
          // **The board is a tab** — see [JourneyAppBar]'s `onOpenBoard` in the
          // app bar above, which is the same switch for the same reason.
          onOpenBoard: () => _openBoard(context),
          onOpenSettings: () => context.router.pushPath(AppRoutes.settings),
        ),
      ],
    );
  }
}

/// One of the loading rings: a 64px circle, its value and its label.
///
/// The 16px gap is [JourneyRingsRow.labelGap]'s, and the two text bones are
/// drawn as fractions because the real value is a percentage or a count whose
/// width the server decides.
class _RingBone extends StatelessWidget {
  const _RingBone();

  @override
  Widget build(BuildContext context) => const Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      EvaBoneCircle(size: JourneyRingsRow.ringSize),
      SizedBox(height: JourneyRingsRow.labelGap),
      FractionallySizedBox(widthFactor: 0.5, child: EvaBoneLine(height: 10)),
      SizedBox(height: 4),
      FractionallySizedBox(widthFactor: 0.9, child: EvaBoneLine(height: 8)),
    ],
  );
}

/// One line of the loading account list, at `SettingsTile`'s own box.
class _AccountRowBone extends StatelessWidget {
  const _AccountRowBone();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 15, horizontal: 4),
    child: Row(
      children: <Widget>[
        Expanded(
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 0.42,
            child: EvaBoneLine(height: 12),
          ),
        ),
        SizedBox(width: 12),
        EvaBoneLine(width: 6, height: 10),
      ],
    ),
  );
}
