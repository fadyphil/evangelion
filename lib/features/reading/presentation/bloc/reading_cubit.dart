import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/scripture_verse.dart';
import 'package:evangelion/features/reading/domain/usecases/load_scripture.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reading_cubit.freezed.dart';

enum ReadingStatus { loading, ready, failed }

@freezed
final class ReadingState with _$ReadingState {
  const ReadingState({
    this.status = ReadingStatus.loading,
    this.scripture,
    this.failure,
    this.textSizePanelOpen = false,
    this.isRefreshing = false,
  });

  final ReadingStatus status;

  final ScriptureText? scripture;

  final Failure? failure;

  final bool textSizePanelOpen;

  /// **A refresh is in flight over a passage that is already on screen.**
  ///
  /// It is not a [ReadingStatus] arm, and that is deliberate: `loading` means
  /// "there is nothing to read yet" and is rendered as a skeleton, while a
  /// refresh must leave the verses exactly where they are (`reading_page.dart`
  /// wraps the list, not the skeleton). Folding the two into one enum would
  /// force the page to guess which kind of loading it is looking at.
  ///
  /// It is also not the same as [failure]: a failed refresh keeps the passage
  /// and clears this flag, so the reader is never dropped from a reading they
  /// can still read onto an error screen they cannot.
  final bool isRefreshing;
}

class ReadingCubit extends Cubit<ReadingState> {
  ReadingCubit({required this.loadScripture}) : super(const ReadingState());

  final LoadScripture loadScripture;

  /// Monotonic load number. The dial moves before any response lands, so
  /// two loads can be in flight at once; only the newest may emit. A slower
  /// earlier response is dropped rather than allowed to repaint the screen
  /// with the arm the reader already left.
  int _loadSerial = 0;

  Future<void> load(ReadingLanguage language) async {
    final int serial = ++_loadSerial;
    emit(_loading());
    final Result<ScriptureText> result = await loadScripture(language);
    if (serial != _loadSerial || isClosed) return;
    switch (result) {
      case Right<Failure, ScriptureText>(:final ScriptureText value):
        emit(_ready(value));
      case Left<Failure, ScriptureText>(value: final failure):
        emit(_failed(failure));
    }
  }

  Future<void> retry(ReadingLanguage language) => load(language);

  /// **Pull-to-refresh.** Asks the port again with the cache bypassed and
  /// keeps the current passage on screen for the whole round trip.
  ///
  /// Three behaviours are the whole contract, and each is a test:
  ///
  /// * the passage is **not** cleared first — no skeleton, no flash;
  /// * a **failure** leaves the passage in place and only clears
  ///   [ReadingState.isRefreshing] — a refresh that failed is not a reason to
  ///   take a readable passage away;
  /// * a **newer** load supersedes it, through the same [_loadSerial] guard a
  ///   language change uses, so a slow refresh cannot repaint the arm the
  ///   reader already left.
  ///
  /// With nothing on screen for [language] there is nothing to preserve, so it
  /// delegates to [load] — the same request, minus the force.
  Future<void> refresh(ReadingLanguage language) async {
    final ScriptureText? current = state.scripture;
    if (current == null || current.language != language) {
      return load(language);
    }

    final int serial = ++_loadSerial;
    emit(state.copyWith(isRefreshing: true));

    final Result<ScriptureText> result = await loadScripture.refresh(language);
    if (serial != _loadSerial || isClosed) return;

    switch (result) {
      case Right<Failure, ScriptureText>(:final ScriptureText value):
        emit(_ready(value));
      case Left<Failure, ScriptureText>():
        emit(state.copyWith(isRefreshing: false));
    }
  }

  void toggleTextSizePanel() =>
      emit(state.copyWith(textSizePanelOpen: !state.textSizePanelOpen));

  /// **`isRefreshing` is NOT carried across a load**, deliberately: a load
  /// supersedes any refresh in flight (the serial guard drops that refresh's
  /// response), so carrying the flag would leave a spinner that nothing can
  /// ever clear.
  ReadingState _loading() =>
      ReadingState(textSizePanelOpen: state.textSizePanelOpen);

  ReadingState _ready(ScriptureText passage) => ReadingState(
    status: ReadingStatus.ready,
    scripture: passage,
    textSizePanelOpen: state.textSizePanelOpen,
  );

  ReadingState _failed(Failure failure) => ReadingState(
    status: ReadingStatus.failed,
    failure: failure,
    textSizePanelOpen: state.textSizePanelOpen,
  );
}
