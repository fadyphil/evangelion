import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/settings_scope.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/core/navigation/dock_tabs.dart';
import 'package:evangelion/features/leaderboard/domain/leaderboard_ranking.dart';
import 'package:evangelion/features/leaderboard/presentation/bloc/leaderboard_cubit.dart';
import 'package:evangelion/features/leaderboard/presentation/widgets/communion_app_bar.dart';
import 'package:evangelion/features/leaderboard/presentation/widgets/communion_cheer_toast.dart';
import 'package:evangelion/features/leaderboard/presentation/widgets/communion_countdown_line.dart';
import 'package:evangelion/features/leaderboard/presentation/widgets/communion_podium.dart';
import 'package:evangelion/features/leaderboard/presentation/widgets/communion_segmented_controls.dart';
import 'package:evangelion/features/leaderboard/presentation/widgets/communion_you_card.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class CommunionPage extends StatelessWidget {
  const CommunionPage({super.key, this.cubit});

  final LeaderboardCubit? cubit;

  static const double kBottomClearance = 130;

  @override
  Widget build(BuildContext context) {
    final LeaderboardCubit? passed = cubit;
    final LeaderboardCubit resolved = passed ?? getIt<LeaderboardCubit>();

    return EvaTabTickerGate(
      tabIndex: DockTabs.communion,
      child: BlocProvider<LeaderboardCubit>.value(
        value: resolved,
        child: const _CommunionBody(),
      ),
    );
  }
}

class _CommunionBody extends StatefulWidget {
  const _CommunionBody();

  @override
  State<_CommunionBody> createState() => _CommunionBodyState();
}

class _CommunionBodyState extends State<_CommunionBody> {
  LeaderboardWindow? _requested;

  final ValueNotifier<String?> _toastMessage = ValueNotifier<String?>(null);
  Timer? _toastTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_requested == null) _load();
  }

  @override
  void dispose() {
    _toastTimer?.cancel();

    _toastMessage.dispose();
    super.dispose();
  }

  void _load() {
    final LeaderboardCubit cubit = context.read<LeaderboardCubit>();
    _requested = cubit.state.window;
    cubit.load(_requested!);
  }

  void _goBack(BuildContext context) {
    final TabsRouter? tabs = TabsRouterScope.of(context)?.controller;
    if (tabs == null) {
      return;
    }
    final int? previous = tabs.previousIndex;
    tabs.setActiveIndex(
      previous != null && previous >= 0 && previous < DockTabs.count
          ? previous
          : DockTabs.home,
    );
  }

  void _showCheerToast(String message) {
    _toastTimer?.cancel();
    _toastMessage.value = message;
    _toastTimer = Timer(const Duration(milliseconds: 1800), () {
      _toastMessage.value = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;

    final SettingsHandle handle = SettingsScope.handleOf(context);

    final CommunionSettings settings = SettingsScope.communionOf(context);

    return BlocBuilder<LeaderboardCubit, LeaderboardState>(
      builder: (BuildContext context, LeaderboardState state) {
        return NeuralScaffold(
          scrollable: true,
          padding: EdgeInsets.zero,

          overlay: _toastOverlay(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              CommunionAppBar(
                title: strings.leaderboardTitle,
                isVeiled: settings.veilWitnesses,
                onToggleVeil: () {
                  unawaited(
                    handle.setVeilWitnesses(veiled: !settings.veilWitnesses),
                  );
                },
                onBack: () => _goBack(context),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: EvaSpacing.screenHorizontal,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (state.board case final LeaderboardBoard board)
                      CommunionCountdownLine(window: board.window),
                    const SizedBox(height: EvaSpacing.sm),
                    CommunionSegmentedControls(
                      selectedWindow: state.window,
                      selectedMetric: state.metric,
                      onWindowChanged: (LeaderboardWindow window) {
                        HapticFeedback.lightImpact();
                        _requested = window;
                        context.read<LeaderboardCubit>().load(window);
                      },
                      onMetricChanged: (LeaderboardMetric metric) {
                        HapticFeedback.lightImpact();
                        context.read<LeaderboardCubit>().selectMetric(metric);
                      },
                    ),
                    const SizedBox(height: EvaSpacing.md),
                    _animatedContent(context, state, settings),
                  ],
                ),
              ),

              const SizedBox(height: CommunionPage.kBottomClearance),
            ],
          ),
        );
      },
    );
  }

  Widget? _toastOverlay() => ValueListenableBuilder<String?>(
    valueListenable: _toastMessage,
    builder: (BuildContext context, String? message, Widget? child) {
      if (message == null) return const SizedBox.shrink();
      return Stack(
        children: <Widget>[
          Positioned(
            left: 20,
            right: 20,

            bottom: 110,
            child: IgnorePointer(child: CommunionCheerToast(message: message)),
          ),
        ],
      );
    },
  );

  Widget _animatedContent(
    BuildContext context,
    LeaderboardState state,
    CommunionSettings settings,
  ) {
    Widget content = _content(context, state, settings);
    if (state.status == LeaderboardStatus.ready) {
      content = EvaAnimate(
        effects: MotionMoment.screen.entrance(const Offset(0, 12)),
        child: content,
      );
    }
    return content;
  }

  Widget _content(
    BuildContext context,
    LeaderboardState state,
    CommunionSettings settings,
  ) => switch (state.status) {
    LeaderboardStatus.failed => ErrorView(
      message: state.failure?.message ?? '',
      onRetry: () => context.read<LeaderboardCubit>().retry(),

      retryLabel: context.l10n.leaderboardRetry,

      retryFamily: context.l10n.isArabicArm
          ? EvaTypography.arabicFamily
          : EvaTypography.uiFamily,
    ),
    LeaderboardStatus.loading => _loadingBoard(context.l10n),
    LeaderboardStatus.ready => switch (state.board) {
      null => EmptyState(
        icon: Icons.workspace_premium_outlined,
        title: context.l10n.leaderboardEmptyTitle,
        message: context.l10n.leaderboardEmptyBody,
      ),
      final LeaderboardBoard board => _boardContent(
        context,
        state,
        board,
        settings,
      ),
    },
  };

  Widget _loadingBoard(AppLocalizations strings) => EvaSkeleton(
    label: strings.leaderboardLoading,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Padding(
          padding: EdgeInsets.only(top: 16, bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(child: _PodiumBone(orbSize: 40, barHeight: 84)),
              SizedBox(width: 8),
              Expanded(child: _PodiumBone(orbSize: 46, barHeight: 112)),
              SizedBox(width: 8),
              Expanded(child: _PodiumBone(orbSize: 40, barHeight: 84)),
            ],
          ),
        ),
        const EvaBoneBlock(height: _skeletonYouCardHeight),
        const SizedBox(height: EvaSpacing.sm),
        for (int row = 0; row < _skeletonRows; row++) ...<Widget>[
          if (row > 0) const EvaBoneLine(height: 1, radius: 0),
          const _BoardRowBone(),
        ],
      ],
    ),
  );

  static const double _skeletonYouCardHeight = 74;

  static const int _skeletonRows = 4;

  Widget _boardContent(
    BuildContext context,
    LeaderboardState state,
    LeaderboardBoard board,
    CommunionSettings settings,
  ) {
    final AppLocalizations strings = context.l10n;

    if (board.rows.isEmpty) {
      return EmptyState(
        icon: Icons.workspace_premium_outlined,
        title: strings.leaderboardEmptyTitle,
        message: strings.leaderboardEmptyBody,
      );
    }

    final List<LeaderboardRow> sorted = leaderboardOrder(
      board.rows,
      state.metric,
    );
    final LeaderboardRow? reader = leaderboardReaderRow(
      board.rows,
      standingRank: board.standing?.rank,
    );

    final bool showPodium = settings.showPodium;

    final List<LeaderboardRow> listRows = sorted.skip(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showPodium)
          CommunionPodium(
            topRows: sorted.take(3).toList(),
            metric: state.metric,
            isVeiled: settings.veilWitnesses,
            readerStandingRank: board.standing?.rank,
          ),
        CommunionYouCard(
          readerRow: reader,
          sortedRows: sorted,
          metric: state.metric,
          isVeiled: settings.veilWitnesses,

          standing: board.standing,
          fallbackName: state.readerName,
        ),
        const SizedBox(height: EvaSpacing.sm),

        for (final (int index, LeaderboardRow row) in listRows.indexed)
          LeaderboardRowTile(
            row: row,
            isReader:
                board.standing?.rank != null &&
                board.standing!.rank == row.rank,
            displayPosition: leaderboardPositionOf(sorted, row),
            metric: state.metric,
            isVeiled: settings.veilWitnesses,
            isCheered: state.cheered.contains(row.userId),
            entranceIndex: index,
            onCheer: () {
              unawaited(_cheer(row, sorted, settings));
            },
          ),
      ],
    );
  }

  Future<void> _cheer(
    LeaderboardRow row,
    List<LeaderboardRow> sorted,
    CommunionSettings settings,
  ) async {
    final bool cheered = await context.read<LeaderboardCubit>().cheer(
      row.userId,
    );
    if (!cheered || !mounted) return;
    final int pos = leaderboardPositionOf(sorted, row);

    final String name = settings.veilWitnesses
        ? context.l10n.leaderboardWitness(context.l10n.digits(pos))
        : row.fullName;
    _showCheerToast(context.l10n.leaderboardCheerSent(name));
  }
}

class _PodiumBone extends StatelessWidget {
  const _PodiumBone({required this.orbSize, required this.barHeight});

  final double orbSize;
  final double barHeight;

  static const double orbGap = 6;

  static const double valueGap = 4;

  static const double barGap = 8;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Center(child: EvaBoneCircle(size: orbSize)),
      const SizedBox(height: orbGap),
      const FractionallySizedBox(
        alignment: AlignmentDirectional.center,
        widthFactor: 0.82,
        child: EvaBoneLine(height: 10),
      ),
      const SizedBox(height: valueGap),
      const FractionallySizedBox(
        alignment: AlignmentDirectional.center,
        widthFactor: 0.46,
        child: EvaBoneLine(height: 9),
      ),
      const SizedBox(height: barGap),
      EvaBoneBlock(height: barHeight),
    ],
  );
}

class _BoardRowBone extends StatelessWidget {
  const _BoardRowBone();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    child: const Row(
      children: <Widget>[
        EvaBoneLine(width: LeaderboardRowTile.rankWidth * 0.58, height: 10),
        SizedBox(width: EvaSpacing.sm),
        EvaBoneCircle(size: LeaderboardRowTile.markSize),
        SizedBox(width: EvaSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 0.62,
                child: EvaBoneLine(height: 10),
              ),
              SizedBox(height: 5),
              FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 0.38,
                child: EvaBoneLine(height: 8),
              ),
            ],
          ),
        ),
        SizedBox(width: EvaSpacing.md),
        EvaBoneLine(width: 18, height: 12),
      ],
    ),
  );
}
