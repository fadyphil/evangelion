import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:evangelion/app/di/injection.dart';
import 'package:evangelion/app/settings_scope.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/ritual_haptic.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/features/settings/domain/settings_clamps.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_state.dart';
import 'package:evangelion/features/settings/presentation/settings_l10n.dart';
import 'package:evangelion/features/settings/presentation/widgets/workshop_app_bar.dart';
import 'package:evangelion/features/settings/presentation/widgets/workshop_restore_toast.dart';
import 'package:evangelion/features/settings/presentation/widgets/workshop_rows.dart';
import 'package:evangelion/features/settings/presentation/widgets/workshop_segment_row.dart';
import 'package:evangelion/features/settings/presentation/workshop_logic.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

@RoutePage()
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, this.cubit});

  final SettingsCubit? cubit;

  static const EdgeInsets contentPadding = EdgeInsets.fromLTRB(
    EvaSpacing.xxl,
    0,
    EvaSpacing.xxl,
    EvaSpacing.huge,
  );

  static const double groupGap = EvaSpacing.xxl + EvaSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final SettingsCubit? passed = cubit;
    final SettingsCubit resolved = passed ?? getIt<SettingsCubit>();

    return BlocProvider<SettingsCubit>.value(
      value: resolved,
      child: const _SettingsBody(),
    );
  }
}

class _SettingsBody extends StatefulWidget {
  const _SettingsBody();

  @override
  State<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<_SettingsBody> {
  final ValueNotifier<String?> _toastMessage = ValueNotifier<String?>(null);

  Timer? _toastTimer;

  @override
  void dispose() {
    _toastTimer?.cancel();

    _toastMessage.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    _toastTimer?.cancel();
    _toastMessage.value = message;
    _toastTimer = Timer(kRestoreToastDuration, () {
      _toastMessage.value = null;
    });
  }

  Future<void> _restore() async {
    final SettingsCubit cubit = context.read<SettingsCubit>();
    await cubit.restoreDefaults();

    if (!mounted) return;
    if (cubit.state.status == SettingsStatus.failed) return;
    _showToast(context.l10n.settingsRestored);
  }

  Widget? _toastOverlay() => ValueListenableBuilder<String?>(
    valueListenable: _toastMessage,
    builder: (BuildContext context, String? message, Widget? child) {
      if (message == null) return const SizedBox.shrink();
      return Stack(
        children: <Widget>[
          Positioned(
            left: 20,
            right: 20,

            bottom: 110,

            child: IgnorePointer(child: WorkshopRestoreToast(message: message)),
          ),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations strings = context.l10n;

    return NeuralScaffold(
      scrollable: true,
      padding: EdgeInsets.zero,

      overlay: _toastOverlay(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const WorkshopAppBar(),
          const SizedBox(height: SettingsPage.groupGap),
          Padding(
            padding: SettingsPage.contentPadding,
            child: _groups(context, strings),
          ),
        ],
      ),
    );
  }

  Widget _groups(BuildContext context, AppLocalizations strings) {
    final SettingsCubit cubit = context.read<SettingsCubit>();

    final SettingsHandle handle = SettingsScope.handleOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        BlocSelector<SettingsCubit, SettingsState, SettingsStatus>(
          selector: (SettingsState state) => state.status,
          builder: (BuildContext context, SettingsStatus status) =>
              status == SettingsStatus.failed
              ? _SettingsFailureNotice(strings: strings)
              : const SizedBox.shrink(),
        ),

        SettingsGroup(
          label: strings.settingsWsLang,
          children: <Widget>[
            SegmentedControl<ReadingLanguage>(
              values: ReadingLanguage.values,

              selected: selectedLanguageOf(context),

              labelOf: strings.languageLabelFor,

              labelFamilyOf: (ReadingLanguage language) =>
                  language == ReadingLanguage.arabic
                  ? EvaTypography.arabicFamily
                  : EvaTypography.monoFamily,

              semanticLabel: strings.settingsLanguageLabel,
              wide: true,
              onChanged: (ReadingLanguage language) =>
                  unawaited(cubit.setLanguage(language)),
            ),
          ],
        ),
        const SizedBox(height: SettingsPage.groupGap),

        SettingsGroup(
          label: strings.settingsThemeGroup,
          children: <Widget>[
            _SettingRow<(bool, bool)>(
              read: (UserSettings s) => (daylightOnFor(s.themeMode), s.haptics),
              builder: (BuildContext context, (bool, bool) value) =>
                  WorkshopToggleRow(
                    title: strings.settingsDaylight,

                    value: value.$1,
                    onChanged: (bool daylight) {
                      fireRitualHaptic(
                        RitualHaptic.daylightToggled,
                        enabled: value.$2,
                      );
                      unawaited(cubit.setDaylight(daylight: daylight));
                    },
                  ),
            ),
          ],
        ),
        const SizedBox(height: SettingsPage.groupGap),

        SettingsGroup(
          label: strings.settingsWsLight,
          children: <Widget>[
            _SettingRow<bool>(
              read: (UserSettings s) => s.shaderEnabled,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsShaderEngine,
                value: value,
                onChanged: (bool enabled) =>
                    unawaited(cubit.setShaderEnabled(enabled: enabled)),
              ),
            ),
            _SettingRow<CurtainShape>(
              read: (UserSettings s) => s.curtainShape,
              builder: (BuildContext context, CurtainShape value) =>
                  WorkshopSegmentRow<CurtainShape>(
                    title: strings.settingsCurtainShape,
                    values: CurtainShape.values,
                    selected: value,
                    labelOf: (CurtainShape shape) => switch (shape) {
                      CurtainShape.top => strings.settingsCurtainTop,
                      CurtainShape.bottom => strings.settingsCurtainBottom,
                      CurtainShape.sides => strings.settingsCurtainSides,
                      CurtainShape.shafts => strings.settingsCurtainShafts,
                    },
                    onChanged: (CurtainShape shape) =>
                        unawaited(cubit.setCurtainShape(shape)),
                  ),
            ),
            _SettingRow<int>(
              read: (UserSettings s) => s.reach,
              builder: (BuildContext context, int value) => WorkshopSliderRow(
                title: strings.settingsReach,
                value: value,
                min: kReachMin,
                max: kReachMax,
                onChanged: (int reach) => unawaited(cubit.setReach(reach)),
              ),
            ),
            _SettingRow<int>(
              read: (UserSettings s) => s.glow,
              builder: (BuildContext context, int value) => WorkshopSliderRow(
                title: strings.settingsBrightness,
                value: value,
                min: kGlowMin,
                max: kGlowMax,
                onChanged: (int glow) => unawaited(cubit.setGlow(glow)),
              ),
            ),
            _SettingRow<int>(
              read: (UserSettings s) => s.touchGlow,
              builder: (BuildContext context, int value) => WorkshopSliderRow(
                title: strings.settingsTouchGlow,
                value: value,
                min: kTouchGlowMin,
                max: kTouchGlowMax,
                onChanged: (int touchGlow) =>
                    unawaited(cubit.setTouchGlow(touchGlow)),
              ),
            ),
            _SettingRow<int>(
              read: (UserSettings s) => s.hue,
              builder: (BuildContext context, int value) => WorkshopSliderRow(
                title: strings.settingsHue,
                value: value,
                min: kHueMin,
                max: kHueMax,
                onChanged: (int hue) => unawaited(cubit.setHue(hue)),

                after: HueSwatch(hue: value),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.multichromeMelt,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsMultichromeMelt,
                value: value,
                onChanged: (bool melting) =>
                    unawaited(cubit.setMultichromeMelt(melting: melting)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.rayCombing,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsRayCombing,
                value: value,
                onChanged: (bool combing) =>
                    unawaited(cubit.setRayCombing(combing: combing)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.whiteCores,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsWhiteCores,
                value: value,
                onChanged: (bool white) =>
                    unawaited(cubit.setWhiteCores(white: white)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.dotVeil,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsDotVeil,
                value: value,
                onChanged: (bool veiled) =>
                    unawaited(cubit.setDotVeil(veiled: veiled)),
              ),
            ),
          ],
        ),
        const SizedBox(height: SettingsPage.groupGap),

        SettingsGroup(
          label: strings.settingsRitualGroup,
          children: <Widget>[
            _SettingRow<int>(
              read: (UserSettings s) => s.focusDelaySec,
              builder: (BuildContext context, int value) => WorkshopSliderRow(
                title: strings.settingsFocusDelay,
                value: value,
                min: kFocusDelaySecMin,
                max: kFocusDelaySecMax,
                onChanged: (int seconds) =>
                    unawaited(cubit.setFocusDelaySec(seconds)),
              ),
            ),
            _SettingRow<int>(
              read: (UserSettings s) => s.selahLengthSec,
              builder: (BuildContext context, int value) => WorkshopSliderRow(
                title: strings.settingsSelahLength,
                value: value,
                min: kSelahLengthSecMin,
                max: kSelahLengthSecMax,

                step: kSelahLengthSecStep,
                onChanged: (int seconds) =>
                    unawaited(cubit.setSelahLengthSec(seconds)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.breathGuide,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsBreathGuide,
                value: value,
                onChanged: (bool on) => unawaited(cubit.setBreathGuide(on: on)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.vespersAutoDim,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsVespersAutoDim,
                value: value,
                onChanged: (bool on) =>
                    unawaited(cubit.setVespersAutoDim(on: on)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.reducedMotion,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsReduceMotion,
                value: value,

                onChanged: (bool reduced) =>
                    unawaited(cubit.setReducedMotion(reduced: reduced)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.calmMotion,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsCalmMotion,
                value: value,
                onChanged: (bool calm) =>
                    unawaited(cubit.setCalmMotion(calm: calm)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.haptics,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsHaptics,
                value: value,

                onChanged: (bool on) {
                  if (on) {
                    fireRitualHaptic(RitualHaptic.hapticsEnabled, enabled: on);
                  }
                  unawaited(cubit.setHaptics(on: on));
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: SettingsPage.groupGap),

        SettingsGroup(
          label: strings.settingsCommunionGroup,
          children: <Widget>[
            _SettingRow<bool>(
              read: (UserSettings s) => s.veilWitnesses,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsVeilWitnesses,
                value: value,

                onChanged: (bool veiled) =>
                    unawaited(handle.setVeilWitnesses(veiled: veiled)),
              ),
            ),
            _SettingRow<bool>(
              read: (UserSettings s) => s.showPodium,
              builder: (BuildContext context, bool value) => WorkshopToggleRow(
                title: strings.settingsShowPodium,
                value: value,
                onChanged: (bool shown) =>
                    unawaited(handle.setShowPodium(shown: shown)),
              ),
            ),
            _SettingRow<int>(
              read: (UserSettings s) => s.fontStep,
              builder: (BuildContext context, int value) => SettingsTile(
                title: strings.settingsTypeSize,

                trailing: FontSizeStepper(
                  step: value,
                  onChanged: (int step) => unawaited(cubit.setFontStep(step)),
                  labels: FontSizeStepperLabels(
                    decrease: strings.settingsDecreaseFontSize,
                    increase: strings.settingsIncreaseFontSize,

                    track: strings.settingsFontScale,
                  ),
                ),
              ),
            ),

            PreviewLine(text: previewTextFor(isArabic: strings.isArabicArm)),
            WorkshopRestoreRow(
              title: strings.settingsRestoreDefaults,
              onTap: () => unawaited(_restore()),
            ),
          ],
        ),
        const SizedBox(height: SettingsPage.groupGap),

        SettingsGroup(
          label: strings.settingsAbout,
          children: <Widget>[
            WorkshopValueRow(
              title: strings.settingsShaders,
              value: kShadersVersion,
            ),
            WorkshopValueRow(
              title: strings.settingsTokens,
              value: kTokensVersion,
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingRow<T> extends StatelessWidget {
  const _SettingRow({required this.read, required this.builder});

  final T Function(UserSettings settings) read;

  final Widget Function(BuildContext context, T value) builder;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<SettingsCubit, SettingsState, T>(
        selector: (SettingsState state) => read(state.settings),

        builder: builder,
      );
}

class _SettingsFailureNotice extends StatelessWidget {
  const _SettingsFailureNotice({required this.strings});

  final AppLocalizations strings;

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: EvaSpacing.lg,
    vertical: EvaSpacing.lg,
  );

  static const double gap = EvaSpacing.md;

  @override
  Widget build(BuildContext context) {
    void retry() => unawaited(context.read<SettingsCubit>().load());

    return Padding(
      padding: const EdgeInsets.only(
        top: EvaSpacing.sm,
        bottom: SettingsPage.groupGap,
      ),
      child: GlassSurface(
        radius: SettingsTile.radius,
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              liveRegion: true,
              label: strings.settingsPreferencesUnavailable,
              child: ExcludeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline,
                      size: ErrorView.iconSize,
                      color: context.colors.errInk,
                    ),
                    const SizedBox(width: gap),

                    Expanded(
                      child: Text(
                        strings.settingsPreferencesUnavailable,
                        style: arabicAware(
                          Theme.of(context).textTheme.bodyMedium!,
                          Directionality.of(context),
                        ).copyWith(color: context.colors.ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: gap),

            Align(
              alignment: AlignmentDirectional.centerStart,
              child: EvaButton(
                label: strings.settingsRetry,

                labelFamily: arabicAwareFamily(
                  Directionality.of(context),
                  EvaTypography.uiFamily,
                ),
                onPressed: retry,
                expanded: false,
                variant: EvaButtonVariant.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
