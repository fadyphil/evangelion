import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/streak_history_entry.dart';
import 'package:evangelion/core/domain/entities/streak_summary.dart';

abstract interface class StreakRepository {
  Future<Result<StreakSummary>> summary();

  Future<Result<List<StreakHistoryEntry>>> history();
}
