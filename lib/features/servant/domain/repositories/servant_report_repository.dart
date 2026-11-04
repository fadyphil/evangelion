import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/servant/domain/entities/servant_report.dart';

abstract interface class ServantReportRepository {
  Future<Result<ServantReport>> loadDailyReport({
    required int groupId,
    required String date,
  });
}
