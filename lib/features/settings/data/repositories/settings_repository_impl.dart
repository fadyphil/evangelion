import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/core/domain/repositories/settings_repository.dart';
import 'package:evangelion/features/settings/data/datasources/settings_local_data_source.dart';

final class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this._store);

  final SettingsLocalDataSource _store;

  @override
  Future<Result<UserSettings>> load() async {
    try {
      return Result<UserSettings>.of(await _store.read());
    } on Object catch (error) {
      return Result<UserSettings>.left(_unreachable(error));
    }
  }

  @override
  Future<Result<UserSettings>> save(UserSettings settings) async {
    try {
      await _store.write(settings);
      return Result<UserSettings>.of(settings);
    } on Object catch (error) {
      return Result<UserSettings>.left(_unreachable(error));
    }
  }

  static Failure _unreachable(Object error) => Failure(
    kind: FailureKind.storage,
    message: 'The preferences could not be reached: $error',
  );
}
