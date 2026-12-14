import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/leaderboard_board.dart';
import 'package:evangelion/core/domain/repositories/cheer_repository.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/get_board_reader_session.dart';
import 'package:evangelion/features/leaderboard/domain/usecases/load_leaderboard.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_cubit.freezed.dart';

enum LeaderboardStatus { loading, ready, failed }

@freezed
final class LeaderboardState with _$LeaderboardState {
  const LeaderboardState({
    this.status = LeaderboardStatus.loading,
    this.window = LeaderboardWindow.weekly,
    this.board,
    this.failure,
    this.metric = LeaderboardMetric.light,
    this.cheered = const <String>{},
    this.readerName,
  });

  final LeaderboardStatus status;

  final LeaderboardWindow window;

  final LeaderboardBoard? board;

  final Failure? failure;

  final LeaderboardMetric metric;

  final Set<String> cheered;

  final String? readerName;
}

class LeaderboardCubit extends Cubit<LeaderboardState> {
  LeaderboardCubit({
    required this.loadLeaderboard,
    required this.getReaderSession,
    required this.cheerRepository,
  }) : super(const LeaderboardState());

  final LoadLeaderboard loadLeaderboard;

  final GetBoardReaderSession getReaderSession;

  final CheerRepository cheerRepository;

  static const int rowLimit = 50;

  int _generation = 0;

  Future<void> load(LeaderboardWindow window) async {
    final int generation = ++_generation;
    emit(
      LeaderboardState(
        window: window,
        metric: state.metric,
        cheered: state.cheered,
        readerName: state.readerName,
      ),
    );
    final Future<Result<AuthSession>> reader = getReaderSession();
    final Future<Result<Set<String>>> cheers = cheerRepository.cheeredUserIds();
    final Result<LeaderboardBoard> result = await loadLeaderboard(
      LeaderboardQuery(window: window, limit: rowLimit),
    );
    final Result<AuthSession> session = await reader;
    final Result<Set<String>> sessionCheers = await cheers;

    if (generation != _generation) return;

    final String? readerName = switch (session) {
      Right<Failure, AuthSession>(:final AuthSession value) =>
        value.displayName,
      Left<Failure, AuthSession>() => state.readerName,
    };

    final Set<String> cheered = switch (sessionCheers) {
      Right<Failure, Set<String>>(:final Set<String> value) =>
        state.cheered.union(value),
      Left<Failure, Set<String>>() => state.cheered,
    };

    switch (result) {
      case Right<Failure, LeaderboardBoard>(:final LeaderboardBoard value):
        emit(
          LeaderboardState(
            status: LeaderboardStatus.ready,
            window: window,
            board: value,
            metric: state.metric,
            cheered: cheered,
            readerName: readerName,
          ),
        );
      case Left<Failure, LeaderboardBoard>(value: final failure):
        emit(
          LeaderboardState(
            status: LeaderboardStatus.failed,
            window: window,
            failure: failure,
            metric: state.metric,
            cheered: cheered,
            readerName: readerName,
          ),
        );
    }
  }

  Future<void> retry() => load(state.window);

  void selectMetric(LeaderboardMetric metric) {
    if (state.metric == metric) return;
    emit(state.copyWith(metric: metric));
  }

  Future<bool> cheer(String userId) async {
    if (state.cheered.contains(userId)) return false;
    final Result<void> result = await cheerRepository.cheer(userId);
    switch (result) {
      case Right<Failure, void>():
        emit(state.copyWith(cheered: <String>{...state.cheered, userId}));
        return true;
      case Left<Failure, void>():
        return false;
    }
  }
}
