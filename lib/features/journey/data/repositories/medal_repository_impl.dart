import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/features/journey/data/datasources/medal_local_data_source.dart';
import 'package:evangelion/features/journey/domain/medal_repository.dart';

final class MedalRepositoryImpl implements MedalRepository {
  const MedalRepositoryImpl(this._dataSource);

  final MedalLocalDataSource _dataSource;

  @override
  Future<Result<MedalShelf>> shelf() async {
    try {
      return Result<MedalShelf>.of(_dataSource.shelf());
    } on Object catch (error) {
      return Result<MedalShelf>.left(_unreadable(error));
    }
  }

  static Failure _unreadable(Object error) => Failure(
    kind: FailureKind.unknown,
    message: 'The medal shelf could not be read: $error',
  );
}
