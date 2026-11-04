import 'package:dio/dio.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/features/servant/data/datasources/servant_remote_data_source.dart';
import 'package:evangelion/features/servant/data/mappers/report_mapper.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_report_repository.dart';

final class DioServantReportRepository implements ServantReportRepository {
  const DioServantReportRepository({
    required this.dataSource,
    required this.mapper,
    required this.errors,
  });

  final ServantRemoteDataSource dataSource;

  final ReportMapper mapper;

  final ApiErrorMapper errors;

  @override
  Future<Result<ServantReport>> loadDailyReport({
    required int groupId,
    required String date,
  }) async {
    try {
      final Object? body = await dataSource.dailyReport(
        groupId: groupId,
        date: date,
      );
      return mapper.map(body);
    } on DioException catch (error) {
      return Result<ServantReport>.left(errors.fromDioException(error));
    }
  }
}
