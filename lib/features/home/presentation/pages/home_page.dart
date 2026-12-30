import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/settings_scope.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/navigation/app_routes.dart';
import 'package:evangelion/core/navigation/dock_tabs.dart';
import 'package:evangelion/features/home/domain/greeting_period.dart';
import 'package:evangelion/features/home/domain/library_book.dart';
import 'package:evangelion/features/home/presentation/bloc/home_bloc.dart';
import 'package:evangelion/features/home/presentation/widgets/greeting_block.dart';
import 'package:evangelion/features/home/presentation/widgets/last_light_card.dart';
import 'package:evangelion/features/home/presentation/widgets/library_carousel.dart';
import 'package:evangelion/features/home/presentation/widgets/streak_chip.dart';
import 'package:evangelion/features/home/presentation/widgets/verse_of_the_day_card.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class HomePage extends StatefulWidget {
  const HomePage({super.key, this.bloc});

  final HomeBloc? bloc;

  static const double kGreetGutter = 20;

  static const double kGreetTop = 54;

  static const double kGreetBottom = 6;

  static const double kScrollGutter = 14;

  static const double kScrollTop = 6;

  static const double kGreetToCardGap = kGreetBottom + kScrollTop + 14;

  static const double kCardGutter = 14;

  static const double kCardGap = 14;

  static const double kSelahGap = 8;

  static const double kLabelGap = 20;

  static const double kStripGap = 10;

  static const double kBottomClearance = 130;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ValueNotifier<String?> _amen = ValueNotifier<String?>(null);

  Timer? _amenTimer;

  @override
  void dispose() {
    _amenTimer?.cancel();
    _amenTimer = null;

    _amen.dispose();
    super.dispose();
  }

  void _showAmen(String message) {
    _amenTimer?.cancel();
    _amen.value = message;
    _amenTimer = Timer(kSelahAmenDuration, () {
      _amen.value = null;
    });
  }

  Widget? _toastOverlay() => ValueListenableBuilder<String?>(
    valueListenable: _amen,
    builder: (BuildContext context, String? message, Widget? child) {
      if (message == null) return const SizedBox.shrink();
      return Stack(
        children: <Widget>[
          Positioned(
            left: 20,
            right: 20,

            bottom: 110,
            child: IgnorePointer(child: EvaToast(message: message)),
          ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final HomeBloc? passed = widget.bloc;
    final HomeBloc resolved = passed ?? getIt<HomeBloc>();

    final AppLocalizations strings = context.l10n;

    return EvaTabTickerGate(
      tabIndex: DockTabs.home,
      child: NeuralScaffold(
        scrollable: true,

        padding: EdgeInsets.zero,

        overlay: _toastOverlay(),
        child: BlocProvider<HomeBloc>.value(
          value: resolved,
          child: _HomeBody(
            onSelahCompleted: () => _showAmen(strings.homeSelahAmen),
          ),
        ),
      ),
    );
  }
}

const Duration kSelahAmenDuration = Duration(milliseconds: 1800);

class _HomeBody extends StatefulWidget {
  const _HomeBody({required this.onSelahCompleted});

  final VoidCallback onSelahCompleted;

  @override
  State<_HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<_HomeBody> implements AutoRouteAware {
  ReadingLanguage get _language =>
      ReadingLanguage.forLocale(Localizations.localeOf(context).languageCode);

  ReadingLanguage? _requested;

  AutoRouteObserver? _observer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subscribeToRoute();
    if (_requested != _language) {
      _load();
    }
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
    _observer?.unsubscribe(this);
    _observer = observer;

    final RouteData<dynamic>? watched = _watchedRouteData;
    if (watched == null) {
      return;
    }
    observer.subscribe(this, watched);
  }

  RouteData<dynamic>? get _watchedRouteData =>
      TabsRouterScope.of(context)?.controller.routeData;

  void _load() {
    final ReadingLanguage language = _language;
    _requested = language;
    context.read<HomeBloc>().add(HomeStarted(language));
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
    final AppLocalizations strings = context.l10n;

    SettingsScope.ritualOf(context);

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (BuildContext context, HomeState state) {
        final HomeBloc bloc = context.read<HomeBloc>();
        final ReadingLanguage language = _language;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (state.greetingPeriod case final GreetingPeriod period)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HomePage.kGreetGutter,
                  HomePage.kGreetTop,
                  HomePage.kGreetGutter,
                  HomePage.kGreetBottom,
                ),
                child: GreetingBlock(
                  period: period,
                  name: state.readerName,
                  chip: StreakChip(
                    status: state.streakStatus,
                    days: state.streak?.currentStreak,
                    semanticLabel: strings.homeStreakLabel,
                    loadingLabel: strings.homeStreakLoading,
                    daysLabel: strings.homeDays,
                    failureMessage: state.streakFailure?.message,
                    onRetry: () => bloc.add(HomeRetried(language)),
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HomePage.kScrollGutter,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: HomePage.kScrollTop),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HomePage.kCardGutter,
                    ),
                    child: VerseOfTheDayCard(
                      reading: state.reading,
                      failureMessage: state.readingFailure?.message,
                      retryLabel: strings.homeRetry,
                      onRetry: () => bloc.add(HomeRetried(language)),
                      onOpen: () => context.router.pushPath(AppRoutes.reading),
                    ),
                  ),
                  const SizedBox(height: HomePage.kCardGap),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HomePage.kCardGutter,
                    ),
                    child: LastLightCard(
                      status: state.lastLightStatus,
                      entry: state.lastLight,
                      failureMessage: state.lastLightFailure?.message,
                      retryLabel: strings.homeRetry,
                      onRetry: () => bloc.add(HomeRetried(language)),
                      onOpen: () => context.router.pushPath(AppRoutes.reading),
                    ),
                  ),
                  const SizedBox(height: HomePage.kSelahGap),

                  const SizedBox(height: HomePage.kLabelGap),

                  LibraryCarousel(
                    status: state.catalogueStatus,
                    books: state.catalogue ?? const <LibraryBook>[],
                    loadingLabel: strings.homeLibraryLoading,
                    emptyTitle: strings.homeLibraryEmptyTitle,
                    emptyMessage: strings.homeLibraryEmptyMessage,
                    unavailableReason: strings.homeUnavailableSuffix,
                    failureMessage: state.catalogueFailure?.message,
                    retryLabel: strings.homeRetry,
                    onRetry: () => bloc.add(HomeRetried(language)),
                  ),
                  const SizedBox(height: HomePage.kBottomClearance),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
