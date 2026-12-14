library;

import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:get_it/get_it.dart';

final class SettingsHandle {
  SettingsHandle({required this.read, required this.write});

  final UserSettings Function() read;

  final Future<void> Function(UserSettings Function(UserSettings)) write;

  UserSettings get settings => read();

  Future<void> setFontStep(int step) =>
      write((UserSettings current) => current.copyWith(fontStep: step));

  Future<void> setThemeMode(AppThemeMode mode) =>
      write((UserSettings current) => current.copyWith(themeMode: mode));

  Future<void> setLanguage(ReadingLanguage language) =>
      write((UserSettings current) => current.copyWith(language: language));

  Future<void> setReducedMotion({required bool reduced}) =>
      write((UserSettings current) => current.copyWith(reducedMotion: reduced));

  Future<void> setVeilWitnesses({required bool veiled}) =>
      write((UserSettings current) => current.copyWith(veilWitnesses: veiled));

  Future<void> setShowPodium({required bool shown}) =>
      write((UserSettings current) => current.copyWith(showPodium: shown));

  void announce() {
    for (final void Function() listener in List<void Function()>.of(
      _listeners,
    )) {
      listener();
    }
  }

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);

  final List<void Function()> _listeners = <void Function()>[];

  void dispose() => _listeners.clear();
}

bool ritualHapticsEnabled() {
  if (!GetIt.instance.isRegistered<SettingsHandle>()) return false;
  return GetIt.instance<SettingsHandle>().settings.haptics;
}
