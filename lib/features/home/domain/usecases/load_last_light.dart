import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/repositories/streak_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class LoadLastLight implements NoParamsUseCase<StreakHistoryEntry?> {
  const LoadLastLight(this._repository);

  final StreakRepository _repository;

  @override
  Future<Result<StreakHistoryEntry?>> call() async {
    final Result<List<StreakHistoryEntry>> rows = await _repository.history();

    return rows.map((List<StreakHistoryEntry> history) => history.firstOrNull);
  }
}
