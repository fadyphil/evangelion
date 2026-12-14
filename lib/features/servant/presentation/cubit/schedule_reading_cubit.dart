import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/servant/domain/entities/reading_schedule.dart';
import 'package:evangelion/features/servant/domain/entities/schedule_result.dart';
import 'package:evangelion/features/servant/domain/usecases/schedule_reading.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'schedule_reading_cubit.freezed.dart';

enum ScheduleReadingStatus { idle, submitting, scheduled, failed }

enum ScheduleReadingField {
  groupIds,

  date,

  bookNumber,

  startChapter,

  startVerse,

  endChapter,

  endVerse,

  excludedVerses,
}

enum ScheduleReadingFormError {
  emptyGroupIds,

  invalidNumber,

  invalidDate,

  invalidExcludedVerse,

  reversedRange,
}

@freezed
final class ScheduleReadingForm with _$ScheduleReadingForm {
  const ScheduleReadingForm({
    this.groupIdsText = '',
    this.scheduledDateText = '',
    this.bookNumberText = '',
    this.startChapterText = '',
    this.startVerseText = '',
    this.endChapterText = '',
    this.endVerseText = '',
    this.excludedVersesText = '',
    this.generateAiQuestions = false,
  });

  final String groupIdsText;

  final String scheduledDateText;

  final String bookNumberText;

  final String startChapterText;

  final String startVerseText;

  final String endChapterText;

  final String endVerseText;

  final String excludedVersesText;

  final bool generateAiQuestions;
}

@Freezed(copyWith: false)
final class ScheduleReadingState with _$ScheduleReadingState {
  const ScheduleReadingState({
    required this.status,
    this.form = const ScheduleReadingForm(),
    this.result,
    this.failure,
    this.formError,
    this.formField,
  });

  final ScheduleReadingStatus status;

  final ScheduleReadingForm form;

  final ScheduleResult? result;

  final Failure? failure;

  final ScheduleReadingFormError? formError;

  final ScheduleReadingField? formField;
}

class ScheduleReadingCubit extends Cubit<ScheduleReadingState> {
  ScheduleReadingCubit({required this.scheduleReading})
    : super(const ScheduleReadingState(status: ScheduleReadingStatus.idle));

  final ScheduleReading scheduleReading;

  void setGroupIds(String text) =>
      _edit(state.form.copyWith(groupIdsText: text));

  void setScheduledDate(String text) =>
      _edit(state.form.copyWith(scheduledDateText: text));

  void setBookNumber(String text) =>
      _edit(state.form.copyWith(bookNumberText: text));

  void setStartChapter(String text) =>
      _edit(state.form.copyWith(startChapterText: text));

  void setStartVerse(String text) =>
      _edit(state.form.copyWith(startVerseText: text));

  void setEndChapter(String text) =>
      _edit(state.form.copyWith(endChapterText: text));

  void setEndVerse(String text) =>
      _edit(state.form.copyWith(endVerseText: text));

  void setExcludedVerses(String text) =>
      _edit(state.form.copyWith(excludedVersesText: text));

  void setGenerateAiQuestions({required bool generate}) =>
      _edit(state.form.copyWith(generateAiQuestions: generate));

  Future<void> submit() async {
    if (state.status == ScheduleReadingStatus.submitting) return;

    final _ParsedSchedule parsed = _parse(state.form);
    switch (parsed) {
      case _ParsedScheduleRefused(
        :final ScheduleReadingFormError error,
        :final ScheduleReadingField field,
      ):
        emit(
          ScheduleReadingState(
            status: ScheduleReadingStatus.idle,
            form: state.form,
            formError: error,
            formField: field,
          ),
        );
        return;
      case _ParsedScheduleOk(:final ReadingSchedule schedule):
        emit(
          ScheduleReadingState(
            status: ScheduleReadingStatus.submitting,
            form: state.form,
          ),
        );
        final Result<ScheduleResult> result = await scheduleReading(schedule);
        switch (result) {
          case Right<Failure, ScheduleResult>(:final ScheduleResult value):
            emit(
              ScheduleReadingState(
                status: ScheduleReadingStatus.scheduled,
                form: state.form,
                result: value,
              ),
            );
          case Left<Failure, ScheduleResult>(value: final Failure failure):
            emit(
              ScheduleReadingState(
                status: ScheduleReadingStatus.failed,
                form: state.form,
                failure: failure,
              ),
            );
        }
    }
  }

  Future<void> retry() => submit();

  void _edit(ScheduleReadingForm form) => emit(
    ScheduleReadingState(
      status: _statusAfterEdit(),
      form: form,

      result: state.result,
      failure: state.failure,
    ),
  );

  ScheduleReadingStatus _statusAfterEdit() => switch (state.status) {
    ScheduleReadingStatus.submitting => ScheduleReadingStatus.submitting,

    ScheduleReadingStatus.failed => ScheduleReadingStatus.failed,

    ScheduleReadingStatus.scheduled => ScheduleReadingStatus.scheduled,
    ScheduleReadingStatus.idle => ScheduleReadingStatus.idle,
  };
}

sealed class _ParsedSchedule {
  const _ParsedSchedule();
}

final class _ParsedScheduleOk extends _ParsedSchedule {
  const _ParsedScheduleOk(this.schedule);

  final ReadingSchedule schedule;
}

final class _ParsedScheduleRefused extends _ParsedSchedule {
  const _ParsedScheduleRefused(this.error, this.field);

  final ScheduleReadingFormError error;

  final ScheduleReadingField field;
}

final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

_ParsedSchedule _parse(ScheduleReadingForm form) {
  final List<int> groupIds = <int>[];
  for (final String part in form.groupIdsText.split(',')) {
    final String trimmed = part.trim();
    if (trimmed.isEmpty) continue;
    final int? id = int.tryParse(trimmed);
    if (id == null) {
      return const _ParsedScheduleRefused(
        ScheduleReadingFormError.invalidNumber,
        ScheduleReadingField.groupIds,
      );
    }
    groupIds.add(id);
  }
  if (groupIds.isEmpty) {
    return const _ParsedScheduleRefused(
      ScheduleReadingFormError.emptyGroupIds,
      ScheduleReadingField.groupIds,
    );
  }

  final String date = form.scheduledDateText.trim();
  if (!_datePattern.hasMatch(date)) {
    return const _ParsedScheduleRefused(
      ScheduleReadingFormError.invalidDate,
      ScheduleReadingField.date,
    );
  }

  final int? bookNumber = int.tryParse(form.bookNumberText.trim());
  if (bookNumber == null || bookNumber < 1 || bookNumber > 66) {
    return const _ParsedScheduleRefused(
      ScheduleReadingFormError.invalidNumber,
      ScheduleReadingField.bookNumber,
    );
  }

  final int? startChapter = int.tryParse(form.startChapterText.trim());
  if (startChapter == null || startChapter < 1) {
    return const _ParsedScheduleRefused(
      ScheduleReadingFormError.invalidNumber,
      ScheduleReadingField.startChapter,
    );
  }

  final int? startVerse = int.tryParse(form.startVerseText.trim());
  if (startVerse == null || startVerse < 1) {
    return const _ParsedScheduleRefused(
      ScheduleReadingFormError.invalidNumber,
      ScheduleReadingField.startVerse,
    );
  }

  final String endChapterRaw = form.endChapterText.trim();
  int? endChapter;
  if (endChapterRaw.isNotEmpty) {
    endChapter = int.tryParse(endChapterRaw);
    if (endChapter == null || endChapter < 1) {
      return const _ParsedScheduleRefused(
        ScheduleReadingFormError.invalidNumber,
        ScheduleReadingField.endChapter,
      );
    }
  }

  final int? endVerse = int.tryParse(form.endVerseText.trim());
  if (endVerse == null || endVerse < 1) {
    return const _ParsedScheduleRefused(
      ScheduleReadingFormError.invalidNumber,
      ScheduleReadingField.endVerse,
    );
  }

  final List<ExcludedVerse> excluded = <ExcludedVerse>[];
  for (final String part in form.excludedVersesText.split(',')) {
    final String trimmed = part.trim();
    if (trimmed.isEmpty) continue;
    final List<String> pair = trimmed.split(':');
    if (pair.length != 2) {
      return const _ParsedScheduleRefused(
        ScheduleReadingFormError.invalidExcludedVerse,
        ScheduleReadingField.excludedVerses,
      );
    }
    final int? chapter = int.tryParse(pair[0].trim());
    final int? verse = int.tryParse(pair[1].trim());
    if (chapter == null || verse == null) {
      return const _ParsedScheduleRefused(
        ScheduleReadingFormError.invalidExcludedVerse,
        ScheduleReadingField.excludedVerses,
      );
    }
    excluded.add(ExcludedVerse(chapter: chapter, verse: verse));
  }

  final int effectiveEndChapter = endChapter ?? startChapter;
  if (startChapter > effectiveEndChapter ||
      (startChapter == effectiveEndChapter && startVerse > endVerse)) {
    return const _ParsedScheduleRefused(
      ScheduleReadingFormError.reversedRange,
      ScheduleReadingField.startChapter,
    );
  }

  return _ParsedScheduleOk(
    ReadingSchedule(
      groupIds: groupIds,
      scheduledDate: date,
      bookNumber: bookNumber,
      startChapter: startChapter,
      startVerse: startVerse,
      endChapter: endChapter,
      endVerse: endVerse,
      excludedVerses: excluded,
      generateAiQuestions: form.generateAiQuestions,
    ),
  );
}
