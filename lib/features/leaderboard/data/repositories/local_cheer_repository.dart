import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/repositories/cheer_repository.dart';
import 'package:evangelion/features/leaderboard/data/datasources/cheer_local_data_source.dart';
import 'package:fpdart/fpdart.dart';

final class LocalCheerRepository implements CheerRepository {
  const LocalCheerRepository(this._dataSource);

  final CheerLocalDataSource _dataSource;

  @override
  Future<Result<Set<String>>> cheeredUserIds() async =>
      Result<Set<String>>.of(_dataSource.read());

  @override
  Future<Result<void>> cheer(String userId) async {
    _dataSource.add(userId);
    return const Right<Failure, void>(null);
  }
}
