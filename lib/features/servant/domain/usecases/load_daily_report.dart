import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_report_repository.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'load_daily_report.freezed.dart';

@freezed
final class DailyReportQuery with _$DailyReportQuery {
  const DailyReportQuery({required this.groupId, required this.date});

  final int groupId;

  final String date;
}

final class LoadDailyReport
    implements UseCase<DailyReportQuery, ServantReport> {
  const LoadDailyReport(this._repository);

  final ServantReportRepository _repository;

  @override
  Future<Result<ServantReport>> call(DailyReportQuery params) =>
      _repository.loadDailyReport(groupId: params.groupId, date: params.date);
}
