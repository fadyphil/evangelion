import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/core/domain/repositories/settings_repository.dart';
import 'package:evangelion/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:evangelion/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:evangelion/features/settings/domain/usecases/get_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/update_settings.dart';
import 'package:injectable/injectable.dart';

@module
abstract class SettingsModule {
  @lazySingleton
  SettingsLocalDataSource get settingsLocalDataSource =>
      SettingsLocalDataSource();

  @lazySingleton
  SettingsRepository get settingsRepository =>
      SettingsRepositoryImpl(getIt<SettingsLocalDataSource>());

  @lazySingleton
  GetSettings get getSettings => GetSettings(getIt<SettingsRepository>());

  @lazySingleton
  UpdateSettings get updateSettings =>
      UpdateSettings(getIt<SettingsRepository>());
}
