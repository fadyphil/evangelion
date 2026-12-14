library;

import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/auth_session.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/domain/entities/today_reading.dart';
import 'package:evangelion/features/home/domain/greeting_period.dart';
import 'package:evangelion/features/home/domain/library_book.dart';
import 'package:evangelion/features/home/domain/usecases/get_reader_session.dart';
import 'package:evangelion/features/home/domain/usecases/load_last_light.dart';
import 'package:evangelion/features/home/domain/usecases/load_library_catalogue.dart';
import 'package:evangelion/features/home/domain/usecases/load_streak_summary.dart';
import 'package:evangelion/features/home/domain/usecases/load_today_reading.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_bloc.freezed.dart';

enum HomeSectionStatus { loading, ready, failed }

@freezed
sealed class HomeEvent with _$HomeEvent {
  const HomeEvent._();
}

@freezed
final class HomeCleared extends HomeEvent with _$HomeCleared {
  const HomeCleared() : super._();
}

@freezed
final class HomeStarted extends HomeEvent with _$HomeStarted {
  const HomeStarted(this.language) : super._();

  final ReadingLanguage language;
}

@freezed
final class HomeRetried extends HomeEvent with _$HomeRetried {
  const HomeRetried(this.language) : super._();

  final ReadingLanguage language;
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({
    required LoadTodayReading loadTodayReading,
    required LoadStreakSummary loadStreakSummary,
    required LoadLastLight loadLastLight,
    required LoadLibraryCatalogue loadLibraryCatalogue,
    required GetReaderSession getReaderSession,
    DateTime Function()? now,
  }) : this._(
         loadTodayReading,
         loadStreakSummary,
         loadLastLight,
         loadLibraryCatalogue,
         getReaderSession,
         now ?? DateTime.now,
       );

  HomeBloc._(
    this._loadTodayReading,
    this._loadStreakSummary,
    this._loadLastLight,
    this._loadLibraryCatalogue,
    this._getReaderSession,
    this._now,
  ) : super(const HomeState()) {
    on<HomeStarted>(_onStarted);
    on<HomeRetried>(_onRetried);
    on<HomeCleared>(_onCleared);
  }

  final LoadTodayReading _loadTodayReading;
  final LoadStreakSummary _loadStreakSummary;
  final LoadLastLight _loadLastLight;
  final LoadLibraryCatalogue _loadLibraryCatalogue;
  final GetReaderSession _getReaderSession;
  final DateTime Function() _now;

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(state.withGreetingPeriod(greetingPeriodFor(_now())));

    final Future<Result<AuthSession>> reader = _getReaderSession();
    final Future<Result<TodayReading>> reading = _loadTodayReading(
      event.language,
    );
    final Future<Result<StreakSummary>> streak = _loadStreakSummary();

    final Future<Result<StreakHistoryEntry?>> lastLight = _loadLastLight();

    final Future<Result<List<LibraryBook>>> catalogue = _loadLibraryCatalogue();

    _emitReader(await reader, emit);
    _emitReading(await reading, emit);
    _emitStreak(await streak, emit);
    _emitLastLight(await lastLight, emit);
    _emitCatalogue(await catalogue, emit);
  }

  Future<void> _onRetried(HomeRetried event, Emitter<HomeState> emit) async {
    final bool retryReading = state.readingStatus == HomeSectionStatus.failed;
    final bool retryStreak = state.streakStatus == HomeSectionStatus.failed;
    final bool retryLastLight =
        state.lastLightStatus == HomeSectionStatus.failed;

    final bool retryCatalogue =
        state.catalogueStatus == HomeSectionStatus.failed;
    if (!retryReading && !retryStreak && !retryLastLight && !retryCatalogue) {
      return;
    }

    emit(
      state.withSection(
        readingStatus: retryReading ? HomeSectionStatus.loading : null,
        streakStatus: retryStreak ? HomeSectionStatus.loading : null,
        lastLightStatus: retryLastLight ? HomeSectionStatus.loading : null,
        catalogueStatus: retryCatalogue ? HomeSectionStatus.loading : null,
      ),
    );

    if (retryReading) {
      _emitReading(await _loadTodayReading(event.language), emit);
    }
    if (retryStreak) {
      _emitStreak(await _loadStreakSummary(), emit);
    }
    if (retryLastLight) {
      _emitLastLight(await _loadLastLight(), emit);
    }
    if (retryCatalogue) {
      _emitCatalogue(await _loadLibraryCatalogue(), emit);
    }
  }

  void _emitReader(Result<AuthSession> result, Emitter<HomeState> emit) {
    emit(
      result.fold<HomeState>(
        (Failure _) => state.withReader(
          status: HomeSectionStatus.ready,
          name: null,
          initials: null,
        ),
        (AuthSession session) => state.withReader(
          status: HomeSectionStatus.ready,
          name: session.displayName,
          initials: session.initials,
        ),
      ),
    );
  }

  void _emitLastLight(
    Result<StreakHistoryEntry?> result,
    Emitter<HomeState> emit,
  ) {
    emit(
      result.fold<HomeState>(
        (Failure failure) => state.withLastLight(
          status: HomeSectionStatus.failed,
          entry: null,
          failure: failure,
        ),
        (StreakHistoryEntry? entry) => state.withLastLight(
          status: HomeSectionStatus.ready,
          entry: entry,
          failure: null,
        ),
      ),
    );
  }

  void _emitCatalogue(
    Result<List<LibraryBook>> result,
    Emitter<HomeState> emit,
  ) {
    emit(
      result.fold<HomeState>(
        (Failure failure) => state.withCatalogue(
          status: HomeSectionStatus.failed,
          books: null,
          failure: failure,
        ),
        (List<LibraryBook> books) => state.withCatalogue(
          status: HomeSectionStatus.ready,
          books: books,
          failure: null,
        ),
      ),
    );
  }

  void _emitReading(Result<TodayReading> result, Emitter<HomeState> emit) {
    emit(
      result.fold<HomeState>(
        (Failure failure) => state.withReading(
          status: HomeSectionStatus.failed,
          reading: null,
          failure: failure,
        ),
        (TodayReading reading) => state.withReading(
          status: HomeSectionStatus.ready,
          reading: reading,
          failure: null,
        ),
      ),
    );
  }

  void _emitStreak(Result<StreakSummary> result, Emitter<HomeState> emit) {
    emit(
      result.fold<HomeState>(
        (Failure failure) => state.withStreak(
          status: HomeSectionStatus.failed,
          streak: null,
          failure: failure,
        ),
        (StreakSummary streak) => state.withStreak(
          status: HomeSectionStatus.ready,
          streak: streak,
          failure: null,
        ),
      ),
    );
  }

  void _onCleared(HomeCleared event, Emitter<HomeState> emit) {
    emit(const HomeState());
  }
}

@Freezed(copyWith: false)
final class HomeState with _$HomeState {
  const HomeState({
    this.readingStatus = HomeSectionStatus.loading,
    this.streakStatus = HomeSectionStatus.loading,
    this.lastLightStatus = HomeSectionStatus.loading,
    this.catalogueStatus = HomeSectionStatus.loading,
    this.readerStatus = HomeSectionStatus.loading,
    this.greetingPeriod,
    this.readerName,
    this.readerInitials,
    this.reading,
    this.readingFailure,
    this.streak,
    this.streakFailure,
    this.lastLight,
    this.lastLightFailure,
    this.catalogue,
    this.catalogueFailure,
  });

  final HomeSectionStatus readingStatus;

  final HomeSectionStatus streakStatus;

  final HomeSectionStatus lastLightStatus;

  final HomeSectionStatus catalogueStatus;

  final HomeSectionStatus readerStatus;

  final GreetingPeriod? greetingPeriod;

  final String? readerName;

  final String? readerInitials;

  final TodayReading? reading;

  final Failure? readingFailure;

  final StreakSummary? streak;

  final Failure? streakFailure;

  final StreakHistoryEntry? lastLight;

  final Failure? lastLightFailure;

  final List<LibraryBook>? catalogue;

  final Failure? catalogueFailure;

  HomeState withGreetingPeriod(GreetingPeriod period) => HomeState(
    greetingPeriod: period,
    readingStatus: readingStatus,
    streakStatus: streakStatus,
    lastLightStatus: lastLightStatus,
    catalogueStatus: catalogueStatus,
    readerStatus: readerStatus,
    readerName: readerName,
    readerInitials: readerInitials,
    reading: reading,
    readingFailure: readingFailure,
    streak: streak,
    streakFailure: streakFailure,
    lastLight: lastLight,
    lastLightFailure: lastLightFailure,
    catalogue: catalogue,
    catalogueFailure: catalogueFailure,
  );

  HomeState withReader({
    required HomeSectionStatus status,
    required String? name,
    required String? initials,
  }) => HomeState(
    readerStatus: status,
    readerName: name,
    readerInitials: initials,
    greetingPeriod: greetingPeriod,
    readingStatus: readingStatus,
    streakStatus: streakStatus,
    lastLightStatus: lastLightStatus,
    catalogueStatus: catalogueStatus,
    reading: reading,
    readingFailure: readingFailure,
    streak: streak,
    streakFailure: streakFailure,
    lastLight: lastLight,
    lastLightFailure: lastLightFailure,
    catalogue: catalogue,
    catalogueFailure: catalogueFailure,
  );

  HomeState withReading({
    required HomeSectionStatus status,
    required TodayReading? reading,
    required Failure? failure,
  }) => HomeState(
    readingStatus: status,
    reading: reading,
    readingFailure: failure,
    greetingPeriod: greetingPeriod,
    streakStatus: streakStatus,
    lastLightStatus: lastLightStatus,
    catalogueStatus: catalogueStatus,
    readerStatus: readerStatus,
    readerName: readerName,
    readerInitials: readerInitials,
    streak: streak,
    streakFailure: streakFailure,
    lastLight: lastLight,
    lastLightFailure: lastLightFailure,
    catalogue: catalogue,
    catalogueFailure: catalogueFailure,
  );

  HomeState withStreak({
    required HomeSectionStatus status,
    required StreakSummary? streak,
    required Failure? failure,
  }) => HomeState(
    streakStatus: status,
    streak: streak,
    streakFailure: failure,
    greetingPeriod: greetingPeriod,
    readingStatus: readingStatus,
    lastLightStatus: lastLightStatus,
    catalogueStatus: catalogueStatus,
    readerStatus: readerStatus,
    readerName: readerName,
    readerInitials: readerInitials,
    reading: reading,
    readingFailure: readingFailure,
    lastLight: lastLight,
    lastLightFailure: lastLightFailure,
    catalogue: catalogue,
    catalogueFailure: catalogueFailure,
  );

  HomeState withLastLight({
    required HomeSectionStatus status,
    required StreakHistoryEntry? entry,
    required Failure? failure,
  }) => HomeState(
    lastLightStatus: status,
    lastLight: entry,
    lastLightFailure: failure,
    greetingPeriod: greetingPeriod,
    readingStatus: readingStatus,
    streakStatus: streakStatus,
    catalogueStatus: catalogueStatus,
    readerStatus: readerStatus,
    readerName: readerName,
    readerInitials: readerInitials,
    reading: reading,
    readingFailure: readingFailure,
    streak: streak,
    streakFailure: streakFailure,
    catalogue: catalogue,
    catalogueFailure: catalogueFailure,
  );

  HomeState withCatalogue({
    required HomeSectionStatus status,
    required List<LibraryBook>? books,
    required Failure? failure,
  }) => HomeState(
    catalogueStatus: status,
    catalogue: books,
    catalogueFailure: failure,
    greetingPeriod: greetingPeriod,
    readingStatus: readingStatus,
    streakStatus: streakStatus,
    lastLightStatus: lastLightStatus,
    readerStatus: readerStatus,
    readerName: readerName,
    readerInitials: readerInitials,
    reading: reading,
    readingFailure: readingFailure,
    streak: streak,
    streakFailure: streakFailure,
    lastLight: lastLight,
    lastLightFailure: lastLightFailure,
  );

  HomeState withSection({
    HomeSectionStatus? readingStatus,
    HomeSectionStatus? streakStatus,
    HomeSectionStatus? lastLightStatus,
    HomeSectionStatus? catalogueStatus,
  }) {
    final HomeSectionStatus nextReading = readingStatus ?? this.readingStatus;
    final HomeSectionStatus nextStreak = streakStatus ?? this.streakStatus;
    final HomeSectionStatus nextLastLight =
        lastLightStatus ?? this.lastLightStatus;
    final HomeSectionStatus nextCatalogue =
        catalogueStatus ?? this.catalogueStatus;
    return HomeState(
      greetingPeriod: greetingPeriod,
      readerStatus: readerStatus,
      readerName: readerName,
      readerInitials: readerInitials,
      readingStatus: nextReading,
      reading: nextReading == HomeSectionStatus.ready ? reading : null,
      readingFailure: nextReading == HomeSectionStatus.failed
          ? readingFailure
          : null,
      streakStatus: nextStreak,
      streak: nextStreak == HomeSectionStatus.ready ? streak : null,
      streakFailure: nextStreak == HomeSectionStatus.failed
          ? streakFailure
          : null,
      lastLightStatus: nextLastLight,
      lastLight: nextLastLight == HomeSectionStatus.ready ? lastLight : null,
      lastLightFailure: nextLastLight == HomeSectionStatus.failed
          ? lastLightFailure
          : null,
      catalogueStatus: nextCatalogue,
      catalogue: nextCatalogue == HomeSectionStatus.ready ? catalogue : null,
      catalogueFailure: nextCatalogue == HomeSectionStatus.failed
          ? catalogueFailure
          : null,
    );
  }

  @override
  String toString() =>
      'HomeState(reading: ${readingStatus.name}, streak: ${streakStatus.name}, '
      'lastLight: ${lastLightStatus.name} '
      '${lastLight?.referenceEn ?? (lastLight == null ? '-' : 'empty')}, '
      'catalogue: ${catalogueStatus.name} ${catalogue?.length ?? '-'}, '
      'reader: ${readerStatus.name} ${readerName ?? '-'}, '
      'period: ${greetingPeriod?.name ?? '-'})';
}
