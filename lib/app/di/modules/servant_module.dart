import 'package:dio/dio.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/network/api_error_mapper.dart';
import 'package:evangelion/features/servant/data/datasources/servant_remote_data_source.dart';
import 'package:evangelion/features/servant/data/mappers/question_mapper.dart';
import 'package:evangelion/features/servant/data/mappers/report_mapper.dart';
import 'package:evangelion/features/servant/data/mappers/schedule_mapper.dart';
import 'package:evangelion/features/servant/data/repositories/dio_servant_admin_repository.dart';
import 'package:evangelion/features/servant/data/repositories/dio_servant_report_repository.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_admin_repository.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_report_repository.dart';
import 'package:evangelion/features/servant/domain/usecases/commit_questions.dart';
import 'package:evangelion/features/servant/domain/usecases/generate_ai_draft.dart';
import 'package:evangelion/features/servant/domain/usecases/load_daily_report.dart';
import 'package:evangelion/features/servant/domain/usecases/schedule_reading.dart';
import 'package:injectable/injectable.dart';

@module
abstract class ServantModule {
  @lazySingleton
  ServantAdminRepository get servantAdminRepository =>
      DioServantAdminRepository(
        dataSource: ServantRemoteDataSource(getIt<Dio>()),
        scheduleMapper: const ScheduleMapper(),
        questionMapper: const QuestionMapper(),
        errors: const ApiErrorMapper(),
      );

  @lazySingleton
  ServantReportRepository get servantReportRepository =>
      DioServantReportRepository(
        dataSource: ServantRemoteDataSource(getIt<Dio>()),
        mapper: const ReportMapper(),
        errors: const ApiErrorMapper(),
      );

  @lazySingleton
  ScheduleReading get scheduleReading =>
      ScheduleReading(getIt<ServantAdminRepository>());

  @lazySingleton
  CommitQuestions get commitQuestions =>
      CommitQuestions(getIt<ServantAdminRepository>());

  @lazySingleton
  GenerateAiDraft get generateAiDraft =>
      GenerateAiDraft(getIt<ServantAdminRepository>());

  @lazySingleton
  LoadDailyReport get loadDailyReport =>
      LoadDailyReport(getIt<ServantReportRepository>());
}
