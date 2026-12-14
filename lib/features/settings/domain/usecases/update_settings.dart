import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/core/domain/repositories/settings_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class UpdateSettings implements UseCase<UserSettings, UserSettings> {
  const UpdateSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<UserSettings>> call(UserSettings params) =>
      _repository.save(params);
}
