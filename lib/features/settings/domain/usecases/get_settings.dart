import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/core/domain/repositories/settings_repository.dart';
import 'package:evangelion/core/domain/usecase/usecase.dart';

final class GetSettings implements NoParamsUseCase<UserSettings> {
  const GetSettings(this._repository);

  final SettingsRepository _repository;

  @override
  Future<Result<UserSettings>> call() => _repository.load();
}
