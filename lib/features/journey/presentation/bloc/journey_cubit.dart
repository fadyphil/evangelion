import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/features/journey/domain/journey_rings.dart';
import 'package:evangelion/features/journey/domain/medal_repository.dart';
import 'package:evangelion/features/journey/domain/usecases/get_journey_reader_session.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_history.dart';
import 'package:evangelion/features/journey/domain/usecases/load_journey_streak_summary.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'journey_cubit.freezed.dart';

enum JourneyStatus { loading, ready, failed }

@freezed
final class JourneyState with _$JourneyState {
  const JourneyState({
    this.status = JourneyStatus.loading,
    this.session,
    this.summary,
    this.rings,
    this.shelf,
    this.failure,
  });

  final JourneyStatus status;

  final AuthSession? session;

  final StreakSummary? summary;

  final JourneyRings? rings;

  final MedalShelf? shelf;

  final Failure? failure;
}

class JourneyCubit extends Cubit<JourneyState> {
  JourneyCubit({
    required this.getReaderSession,
    required this.loadStreakSummary,
    required this.loadStreakHistory,
    required this.medalRepository,
  }) : super(const JourneyState());

  final GetJourneyReaderSession getReaderSession;

  final LoadJourneyStreakSummary loadStreakSummary;

  final LoadJourneyStreakHistory loadStreakHistory;

  final MedalRepository medalRepository;

  int _generation = 0;

  Future<void> load() async {
    final int generation = ++_generation;
    emit(state.copyWith(status: JourneyStatus.loading, failure: null));

    final Future<Result<AuthSession>> session = getReaderSession();
    final Future<Result<StreakSummary>> summary = loadStreakSummary();
    final Future<Result<List<StreakHistoryEntry>>> history =
        loadStreakHistory();
    final Future<Result<MedalShelf>> medals = medalRepository.shelf();

    final Result<AuthSession> sessionResult = await session;
    final Result<StreakSummary> summaryResult = await summary;
    final Result<List<StreakHistoryEntry>> historyResult = await history;
    final Result<MedalShelf> medalsResult = await medals;

    if (generation != _generation) return;

    final Failure? failure =
        _failure(summaryResult) ??
        _failure(historyResult) ??
        _failure(medalsResult);
    if (failure != null) {
      emit(state.copyWith(status: JourneyStatus.failed, failure: failure));
      return;
    }

    final List<StreakHistoryEntry> rows = historyResult.fold(
      (Failure _) => const <StreakHistoryEntry>[],
      (List<StreakHistoryEntry> value) => value,
    );

    emit(
      state.copyWith(
        status: JourneyStatus.ready,
        session: sessionResult.fold(
          (Failure _) => state.session,
          (AuthSession value) => value,
        ),
        summary: summaryResult.fold(
          (Failure _) => null,
          (StreakSummary value) => value,
        ),
        rings: deriveJourneyRings(rows),
        shelf: medalsResult.fold(
          (Failure _) => null,
          (MedalShelf value) => value,
        ),
        failure: null,
      ),
    );
  }

  Future<void> retry() => load();

  static Failure? _failure<T>(Result<T> result) =>
      result.fold((Failure failure) => failure, (T _) => null);
}
