import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_state.freezed.dart';

enum SettingsStatus { loading, ready, failed }

@freezed
final class SettingsState with _$SettingsState {
  const SettingsState({
    required this.settings,
    this.status = SettingsStatus.loading,
    this.failure,
  });

  final SettingsStatus status;

  final UserSettings settings;

  final Failure? failure;
}
