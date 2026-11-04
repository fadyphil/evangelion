import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';

abstract interface class SettingsRepository {
  Future<Result<UserSettings>> load();

  Future<Result<UserSettings>> save(UserSettings settings);
}
