import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class LoadJourneyStreakSummary implements NoParamsUseCase<StreakSummary> {
  const LoadJourneyStreakSummary(this._repository);

  final StreakRepository _repository;

  @override
  Future<Result<StreakSummary>> call() => _repository.summary();
}
