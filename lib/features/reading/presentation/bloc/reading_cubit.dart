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
  });

  final ReadingStatus status;

  final ScriptureText? scripture;

  final Failure? failure;

  final bool textSizePanelOpen;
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

  void toggleTextSizePanel() =>
      emit(state.copyWith(textSizePanelOpen: !state.textSizePanelOpen));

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
