import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';
import 'package:evangelion/features/servant/domain/usecases/load_daily_report.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'servant_report_cubit.freezed.dart';

enum ServantReportStatus { idle, loading, ready, failed }

enum ServantReportFormError { invalidGroupId, missingDate, invalidDate }

@Freezed(copyWith: false)
final class ServantReportState with _$ServantReportState {
  const ServantReportState({
    required this.status,
    this.groupIdText = '',
    this.dateText = '',
    this.report,
    this.failure,
    this.formError,
  });

  final ServantReportStatus status;

  final String groupIdText;

  final String dateText;

  final ServantReport? report;

  final Failure? failure;

  final ServantReportFormError? formError;

  ServantReportState withGroupId(String text) => ServantReportState(
    status: _statusAfterEdit(),
    groupIdText: text,
    dateText: dateText,
    failure: failure,
  );

  ServantReportState withDate(String text) => ServantReportState(
    status: _statusAfterEdit(),
    groupIdText: groupIdText,
    dateText: text,
    failure: failure,
  );

  ServantReportStatus _statusAfterEdit() => switch (status) {
    ServantReportStatus.loading => ServantReportStatus.loading,

    ServantReportStatus.failed => ServantReportStatus.failed,

    ServantReportStatus.ready => ServantReportStatus.idle,
    ServantReportStatus.idle => ServantReportStatus.idle,
  };
}

class ServantReportCubit extends Cubit<ServantReportState> {
  ServantReportCubit({required this.loadDailyReport})
    : super(const ServantReportState(status: ServantReportStatus.idle));

  final LoadDailyReport loadDailyReport;

  void setGroupId(String text) => emit(state.withGroupId(text));

  void setDate(String text) => emit(state.withDate(text));

  Future<void> load() async {
    if (state.status == ServantReportStatus.loading) return;
    final int? groupId = _cohortIn(state.groupIdText);
    if (groupId == null) {
      _emitRefused(ServantReportFormError.invalidGroupId);
      return;
    }
    final String date = state.dateText.trim();
    if (date.isEmpty) {
      _emitRefused(ServantReportFormError.missingDate);
      return;
    }

    if (!_datePattern.hasMatch(date)) {
      _emitRefused(ServantReportFormError.invalidDate);
      return;
    }

    emit(
      ServantReportState(
        status: ServantReportStatus.loading,
        groupIdText: state.groupIdText,
        dateText: state.dateText,
      ),
    );

    final Result<ServantReport> result = await loadDailyReport(
      DailyReportQuery(groupId: groupId, date: date),
    );

    if (!_formStillDescribes(groupId, date)) {
      _emitDropped();
      return;
    }

    switch (result) {
      case Right<Failure, ServantReport>(:final ServantReport value):
        emit(
          ServantReportState(
            status: ServantReportStatus.ready,
            groupIdText: state.groupIdText,
            dateText: state.dateText,
            report: value,
          ),
        );
      case Left<Failure, ServantReport>(value: final Failure failure):
        emit(
          ServantReportState(
            status: ServantReportStatus.failed,
            groupIdText: state.groupIdText,
            dateText: state.dateText,
            failure: failure,
          ),
        );
    }
  }

  Future<void> retry() => load();

  bool _formStillDescribes(int groupId, String date) {
    final int? cohort = _cohortIn(state.groupIdText);
    if (cohort == null) return false;
    if (cohort != groupId) return false;
    return state.dateText.trim() == date;
  }

  static int? _cohortIn(String text) {
    final int? parsed = int.tryParse(text.trim());
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  void _emitDropped() => emit(
    ServantReportState(
      status: ServantReportStatus.idle,
      groupIdText: state.groupIdText,
      dateText: state.dateText,
    ),
  );

  void _emitRefused(ServantReportFormError error) => emit(
    ServantReportState(
      status: ServantReportStatus.idle,
      groupIdText: state.groupIdText,
      dateText: state.dateText,
      formError: error,
    ),
  );
}

final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
