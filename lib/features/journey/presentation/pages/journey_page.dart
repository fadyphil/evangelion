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
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class JourneyPage extends StatelessWidget {
  const JourneyPage({super.key, this.cubit});

  final JourneyCubit? cubit;

  static const double kScrollTopPadding = 6;

  static const double kScrollGutter = 14;

  static const double kBottomClearance = 130;

  @override
  Widget build(BuildContext context) {
    final JourneyCubit? passed = cubit;
    final JourneyCubit resolved = passed ?? getIt<JourneyCubit>();

    return EvaTabTickerGate(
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
  bool _loaded = false;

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

    final RouteData<dynamic>? watched = _watchedRouteData;
    if (watched == null) {
      return;
    }
    _observer?.unsubscribe(this);
    _observer = observer;
    observer.subscribe(this, watched);
  }

  RouteData<dynamic>? get _watchedRouteData =>
      TabsRouterScope.of(context)?.controller.routeData;

  void _load() {
    unawaited(context.read<JourneyCubit>().load());
  }

  void _openBoard(BuildContext context) {
    TabsRouterScope.of(context)?.controller.setActiveIndex(DockTabs.communion);
  }

  @override
  void didPopNext() {
    _load();
  }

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
          scrollable: true,

          padding: EdgeInsets.zero,
          child: Column(
            children: <Widget>[
              JourneyAppBar(
                onOpenBoard: () => _openBoard(context),
                onOpenSettings: () =>
                    context.router.pushPath(AppRoutes.settings),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  JourneyPage.kScrollGutter,
                  JourneyPage.kScrollTopPadding,
                  JourneyPage.kScrollGutter,
                  0,
                ),
                child: _content(context, state),
              ),

              const SizedBox(height: JourneyPage.kBottomClearance),
            ],
          ),
        );
      },
    );
  }

  Widget _content(BuildContext context, JourneyState state) =>
      switch (state.status) {
        JourneyStatus.failed => ErrorView(
          message: state.failure?.message ?? '',
          onRetry: () => context.read<JourneyCubit>().retry(),

          retryLabel: context.l10n.journeyRetry,

          retryFamily: context.l10n.isArabicArm
              ? EvaTypography.arabicFamily
              : EvaTypography.uiFamily,
        ),
        JourneyStatus.loading => _skeleton(context.l10n),
        JourneyStatus.ready => _ready(context, state),
      };

  Widget _skeleton(AppLocalizations strings) => EvaSkeleton(
    label: strings.journeyLoading,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(
            top: JourneyOrb.gapAbove,
            bottom: JourneyOrb.gapBelow,
          ),
          child: Center(child: EvaBoneCircle(size: JourneyOrb.size)),
        ),

        const Center(child: EvaBoneLine(width: 152, height: 18)),
        const SizedBox(height: JourneyRoleLine.gapAbove),
        const Center(child: EvaBoneLine(width: 112, height: 9)),
        const SizedBox(height: JourneyRoleLine.gapBelow),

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

  Widget _ready(BuildContext context, JourneyState state) {
    final AppLocalizations strings = context.l10n;
    final EvaColors colors = context.colors;

    final JourneyRings rings = state.rings!;
    final MedalShelf shelf = state.shelf!;
    final StreakSummary summary = state.summary!;

    final List<Color> strokes = journeyRingStrokes(colors);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        JourneyOrb(
          monogram: state.session?.initials ?? '?',

          semanticLabel: state.session?.displayName ?? '',
        ),
        JourneyReaderName(name: state.session?.displayName ?? ''),
        const JourneyRoleLine(),
        JourneyHeroNumber(streak: summary.currentStreak),
        JourneyRingsRow(
          rings: <JourneyRing>[
            JourneyRing(
              label: strings.journeyRingVerses,
              value: journeyPercent(strings, rings.completion),
              fraction: rings.completion,
              stroke: strokes[0],
            ),

            JourneyRing(
              label: strings.journeyRingQuizzes,
              value: strings.digits(rings.answered),
              fraction: rings.answeredShare,
              stroke: strokes[1],
            ),

            JourneyRing(
              label: strings.journeyRingAccuracy,
              value: journeyPercent(strings, rings.accuracy),
              fraction: rings.accuracy,
              stroke: strokes[2],
            ),
          ],
        ),
        JourneyMedalsLabel(earned: shelf.earned.length, total: shelf.total),

        if (shelf.earned.isEmpty)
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
                  label: medal.label(strings),
                  emblem: medal.emblem,
                  bloom: medal.bloom,
                ),
            ],
          ),
        const JourneyAccountLabel(),
        JourneyAccountRows(
          onOpenBoard: () => _openBoard(context),
          onOpenSettings: () => context.router.pushPath(AppRoutes.settings),
        ),
      ],
    );
  }
}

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
