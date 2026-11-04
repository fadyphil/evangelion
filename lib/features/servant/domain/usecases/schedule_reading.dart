import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';
import 'package:evangelion/features/servant/domain/entities/reading_schedule.dart';
import 'package:evangelion/features/servant/domain/entities/schedule_result.dart';
import 'package:evangelion/features/servant/domain/repositories/servant_admin_repository.dart';

final class ScheduleReading
    implements UseCase<ReadingSchedule, ScheduleResult> {
  const ScheduleReading(this._repository);

  final ServantAdminRepository _repository;

  @override
  Future<Result<ScheduleResult>> call(ReadingSchedule params) =>
      _repository.scheduleReading(params);
}
