import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class LoadJourneyStreakHistory
    implements NoParamsUseCase<List<StreakHistoryEntry>> {
  const LoadJourneyStreakHistory(this._repository);

  final StreakRepository _repository;

  @override
  Future<Result<List<StreakHistoryEntry>>> call() => _repository.history();
}
