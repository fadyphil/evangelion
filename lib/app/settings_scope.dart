import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/settings_handle.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:flutter/material.dart';

export 'package:evangelion/app/settings_handle.dart' show SettingsHandle;

typedef RitualSettings = ({
  int focusDelaySec,
  int selahLengthSec,
  bool breathGuide,
  bool reducedMotion,
  bool haptics,
});

typedef CommunionSettings = ({bool veilWitnesses, bool showPodium});

typedef ReadingSettings = ({int fontStep, ReadingLanguage? language});

class SettingsScope extends StatefulWidget {
  const SettingsScope({
    required this.handle,
    required super.key,
    required this.child,
  });

  final SettingsHandle handle;

  final Widget child;

  static SettingsHandle handleOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SettingsInherited>()?.handle ??
      getIt<SettingsHandle>();

  static SettingsHandle of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_SettingsInherited>()
          ?.handle ??
      getIt<SettingsHandle>();

  static RitualSettings ritualOf(BuildContext context) =>
      _sliceOf<RitualSettings>(context, _ritualProjection);

  static CommunionSettings communionOf(BuildContext context) =>
      _sliceOf<CommunionSettings>(context, _communionProjection);

  static ReadingSettings readingOf(BuildContext context) =>
      _sliceOf<ReadingSettings>(context, _readingProjection);

  static T _sliceOf<T>(
    BuildContext context,
    T Function(UserSettings settings) fallback,
  ) {
    final _SliceInherited<T>? slice = context
        .dependOnInheritedWidgetOfExactType<_SliceInherited<T>>();
    if (slice != null) return slice.slice;
    return fallback(getIt<SettingsHandle>().settings);
  }

  @override
  State<SettingsScope> createState() => _SettingsScopeState();
}

RitualSettings _ritualProjection(UserSettings settings) => (
  focusDelaySec: settings.focusDelaySec,
  selahLengthSec: settings.selahLengthSec,
  breathGuide: settings.breathGuide,
  reducedMotion: settings.reducedMotion,
  haptics: settings.haptics,
);

CommunionSettings _communionProjection(UserSettings settings) =>
    (veilWitnesses: settings.veilWitnesses, showPodium: settings.showPodium);

ReadingSettings _readingProjection(UserSettings settings) =>
    (fontStep: settings.fontStep, language: settings.language);

class _SettingsScopeState extends State<SettingsScope> {
  late _SettingsBridge _bridge = _SettingsBridge(widget.handle);

  late _SliceBridge<RitualSettings> _ritual = _SliceBridge<RitualSettings>(
    widget.handle,
    _ritualProjection,
  );
  late _SliceBridge<CommunionSettings> _communion =
      _SliceBridge<CommunionSettings>(widget.handle, _communionProjection);
  late _SliceBridge<ReadingSettings> _reading = _SliceBridge<ReadingSettings>(
    widget.handle,
    _readingProjection,
  );

  @override
  void didUpdateWidget(SettingsScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.handle, widget.handle)) {
      _bridge.dispose();
      _bridge = _SettingsBridge(widget.handle);

      _ritual.dispose();
      _communion.dispose();
      _reading.dispose();
      _ritual = _SliceBridge<RitualSettings>(widget.handle, _ritualProjection);
      _communion = _SliceBridge<CommunionSettings>(
        widget.handle,
        _communionProjection,
      );
      _reading = _SliceBridge<ReadingSettings>(
        widget.handle,
        _readingProjection,
      );
    }
  }

  @override
  void dispose() {
    _bridge.dispose();
    _ritual.dispose();
    _communion.dispose();
    _reading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _SettingsInherited(
    notifier: _bridge,
    handle: widget.handle,
    child: _publishSlices(widget.child),
  );

  Widget _publishSlices(Widget child) => _SliceInherited<RitualSettings>(
    notifier: _ritual,
    child: _SliceInherited<CommunionSettings>(
      notifier: _communion,
      child: _SliceInherited<ReadingSettings>(notifier: _reading, child: child),
    ),
  );
}

class _SettingsInherited extends InheritedNotifier<_SettingsBridge> {
  const _SettingsInherited({
    required _SettingsBridge notifier,
    required this.handle,
    required super.child,
  }) : super(notifier: notifier);

  final SettingsHandle handle;
}

class _SliceInherited<T> extends InheritedNotifier<_SliceBridge<T>> {
  const _SliceInherited({
    required _SliceBridge<T> notifier,
    required super.child,
  }) : super(notifier: notifier);

  T get slice => notifier!.slice;
}

class _SettingsBridge extends ChangeNotifier {
  _SettingsBridge(this.handle) {
    handle.addListener(_forward);
  }

  final SettingsHandle handle;

  bool _disposed = false;

  void _forward() {
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;

    handle.removeListener(_forward);
    super.dispose();
  }
}

class _SliceBridge<T> extends ChangeNotifier {
  _SliceBridge(this.handle, this._project) {
    handle.addListener(_forward);
    _slice = _project(handle.settings);
  }

  final SettingsHandle handle;

  final T Function(UserSettings settings) _project;

  late T _slice;

  T get slice => _slice;

  bool _disposed = false;

  void _forward() {
    if (_disposed) return;
    final T next = _project(handle.settings);

    if (next == _slice) return;
    _slice = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    handle.removeListener(_forward);
    super.dispose();
  }
}
