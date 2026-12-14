import 'dart:io';

import 'package:evangelion/core/common/app_config.dart';
import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/common/result.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';

import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/core/domain/repositories/settings_repository.dart';
import 'package:evangelion/features/settings/domain/usecases/get_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/update_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_state.dart';
import 'package:evangelion/features/settings/presentation/widgets/workshop_restore_toast.dart';
import 'package:evangelion/features/settings/presentation/workshop_logic.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/settings_harness.dart';

void main() {
  final AppLocalizationsEn strings = AppLocalizationsEn();

  group('the seven groups, in the prototype\'s DOM order', () {
    testWidgets(
      'the seven headers, above one another, in the prototype\'s order',
      (WidgetTester tester) async {
        await pumpSettings(tester);

        final List<String> expected = <String>[
          strings.settingsWsLang,
          strings.settingsThemeGroup,
          strings.settingsWsLight,
          strings.settingsRitualGroup,
          strings.settingsCommunionGroup,
          strings.settingsAbout,
        ];

        expect(find.byType(SettingsGroup), findsNWidgets(7));
        expect(
          tester
              .widgetList<SettingsGroup>(find.byType(SettingsGroup))
              .map((SettingsGroup group) => group.label),
          expected,
          reason:
              'the tree order is the DOM order: `eva/redesign.html:645`, `:649`, '
              '`:651`, `:666`, `:682`, `:690`, `:696`',
        );

        final List<double> tops = <double>[
          for (final String label in expected)
            tester.getTopLeft(find.text(label.toUpperCase())).dy,
        ];
        expect(
          tops,
          orderedEquals(<double>[...tops]..sort()),
          reason:
              'each header is above the next one. The order of the groups is the '
              'one claim a "the seven headers are on screen" assertion cannot make.',
        );
      },
    );

    testWidgets('and twenty-nine interactive controls, of four kinds', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      expect(find.byType(EvaToggle), findsNWidgets(16));

      expect(find.byType(EvaRangeSlider), findsNWidgets(8));

      expect(find.byType(SegmentedControl<ReadingLanguage>), findsOneWidget);
      expect(find.byType(SegmentedControl<CurtainShape>), findsOneWidget);

      expect(find.byType(FontSizeStepper), findsOneWidget);
    });
  });

  group('the restore row', () {
    testWidgets('it is the only tappable row on the screen', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      final List<SettingsTile> tappable = <SettingsTile>[
        for (final SettingsTile tile in tester.widgetList<SettingsTile>(
          find.byType(SettingsTile),
        ))
          if (tile.onTap != null) tile,
      ];

      expect(
        tappable,
        hasLength(1),
        reason:
            '`:695` is the one `.srow` without `cursor:default`. Every other row '
            'is inert, and a row that answers a tap with nothing is a control '
            'that lies.',
      );
      expect(tappable.single.title, strings.settingsRestoreDefaults);
    });

    testWidgets('it restores the twenty-three fields the prototype restores', (
      WidgetTester tester,
    ) async {
      final SettingsCubit cubit = await pumpSettings(
        tester,
        stored: const UserSettings(
          shaderEnabled: false,
          curtainShape: CurtainShape.shafts,
          reach: 100,
          glow: 40,
          touchGlow: 0,
          hue: 100,
          multichromeMelt: true,
          rayCombing: false,
          whiteCores: false,
          dotVeil: true,
          focusDelaySec: 10,
          selahLengthSec: 20,
          breathGuide: false,
          vespersAutoDim: false,
          veilWitnesses: true,
          showPodium: false,
        ),
      );

      expect(
        cubit.state.settings.reach,
        100,
        reason:
            'the harness seeds the store, and the store is what the cubit read. '
            'A seed that did not reach it would leave every field at its default '
            'and make the reset a no-op that looks like a pass.',
      );
      expect(cubit.state.settings.curtainShape, CurtainShape.shafts);
      expect(cubit.state.settings.veilWitnesses, isTrue);

      await _tapRestore(tester);

      final UserSettings after = cubit.state.settings;

      expect(
        <String, Object>{
          'shaderEnabled': after.shaderEnabled,
          'curtainShape': after.curtainShape,
          'reach': after.reach,
          'glow': after.glow,
          'touchGlow': after.touchGlow,
          'hue': after.hue,
          'multichromeMelt': after.multichromeMelt,
          'rayCombing': after.rayCombing,
          'whiteCores': after.whiteCores,
          'dotVeil': after.dotVeil,
          'focusDelaySec': after.focusDelaySec,
          'selahLengthSec': after.selahLengthSec,
          'breathGuide': after.breathGuide,
          'vespersAutoDim': after.vespersAutoDim,
          'veilWitnesses': after.veilWitnesses,
          'showPodium': after.showPodium,
        },
        <String, Object>{
          'shaderEnabled': true,
          'curtainShape': CurtainShape.top,
          'reach': 42,
          'glow': 100,
          'touchGlow': 55,
          'hue': 312,
          'multichromeMelt': false,
          'rayCombing': true,
          'whiteCores': true,
          'dotVeil': false,
          'starsOn': true,
          'constellationsOn': true,
          'starCount': 44,
          'starBrightness': 100,
          'twinkle': true,
          'focusDelaySec': 4,
          'selahLengthSec': 60,
          'breathGuide': true,
          'vespersAutoDim': true,
          'veilWitnesses': false,
          'showPodium': true,
        },
      );
    });

    testWidgets('and it leaves the six the prototype leaves alone', (
      WidgetTester tester,
    ) async {
      final SettingsCubit cubit = await pumpSettings(
        tester,
        stored: const UserSettings(
          language: ReadingLanguage.arabic,
          themeMode: AppThemeMode.light,
          fontStep: 5,
          reducedMotion: true,
          calmMotion: true,
          haptics: false,
        ),
      );

      expect(cubit.state.settings.language, ReadingLanguage.arabic);
      expect(cubit.state.settings.themeMode, AppThemeMode.light);
      expect(cubit.state.settings.fontStep, 5);
      expect(cubit.state.settings.reducedMotion, isTrue);
      expect(cubit.state.settings.calmMotion, isTrue);
      expect(cubit.state.settings.haptics, isFalse);

      await _tapRestore(tester);

      final UserSettings after = cubit.state.settings;
      expect(
        <String, Object?>{
          'language': after.language,
          'themeMode': after.themeMode,
          'fontStep': after.fontStep,
          'reducedMotion': after.reducedMotion,
          'calmMotion': after.calmMotion,
          'haptics': after.haptics,
        },
        <String, Object?>{
          'language': ReadingLanguage.arabic,

          'themeMode': AppThemeMode.light,
          'fontStep': 5,
          'reducedMotion': true,

          'calmMotion': true,
          'haptics': false,
        },
      );
    });

    testWidgets('and it raises the confirmation toast', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      expect(find.byType(WorkshopRestoreToast), findsNothing);

      await _tapRestore(tester);

      expect(find.byType(WorkshopRestoreToast), findsOneWidget);
      expect(find.text(strings.settingsRestored), findsOneWidget);
    });

    testWidgets('and the toast is still up one millisecond before 1800ms', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);
      await _tapRestore(tester);
      expect(find.byType(WorkshopRestoreToast), findsOneWidget);

      await tester.pump(
        kRestoreToastDuration - const Duration(milliseconds: 1),
      );
      expect(
        find.byType(WorkshopRestoreToast),
        findsOneWidget,
        reason:
            'the prototype holds the toast for 1800ms (`:1393`), and a toast that '
            'went away early would be a confirmation the reader did not have time '
            'to read.',
      );

      await tester.pump(const Duration(milliseconds: 2));
      expect(find.byType(WorkshopRestoreToast), findsNothing);
    });
  });

  group('the restore, and a write that fails', () {
    testWidgets(
      'a failed write raises NO toast, and the notice speaks instead',
      (WidgetTester tester) async {
        final SettingsCubit cubit = _cubitThatFailsToWrite();
        addTearDown(cubit.close);

        await pumpSettings(tester, cubit: cubit);
        expect(
          cubit.state.status,
          SettingsStatus.ready,
          reason:
              'sanity: the read succeeded, so the failure below is the write',
        );
        expect(find.byType(WorkshopRestoreToast), findsNothing);

        await _tapRestore(tester);

        expect(cubit.state.status, SettingsStatus.failed);
        expect(
          find.byType(WorkshopRestoreToast),
          findsNothing,
          reason:
              'the write was refused, so nothing was restored and the confirmation '
              'would be a lie.',
        );
        expect(
          find.text(strings.settingsPreferencesUnavailable),
          findsOneWidget,
          reason: 'the failure notice speaks instead — one sentence about one event.',
        );
      },
    );

    testWidgets('and the settings roll back to what the store confirmed', (
      WidgetTester tester,
    ) async {
      final SettingsCubit cubit = _cubitThatFailsToWrite();
      addTearDown(cubit.close);

      await pumpSettings(tester, cubit: cubit);
      final UserSettings before = cubit.state.settings;
      expect(
        before.reach,
        100,
        reason: 'sanity: the store holds something the reset would change',
      );

      await _tapRestore(tester);

      expect(
        cubit.state.settings,
        before,
        reason:
            'the optimistic emit is undone by the store\'s answer. A screen that '
            'showed restored values over a refused write would show the reader a '
            'state the device does not have.',
      );
    });
  });

  group('the version chip', () {
    testWidgets('it carries the app\'s real version, and `pubspec.yaml` agrees', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      expect(find.text(AppConfig.appVersion), findsOneWidget);
      expect(
        find.text('v1.2'),
        findsNothing,
        reason:
            '`:642` writes `v1.2`, and that is the design system\'s version — the '
            'same string the About group\'s "Tokens" row carries (`:698`).',
      );

      final String pubspec = File('pubspec.yaml').readAsStringSync();
      final RegExpMatch version = RegExp(
        r'^version:\s*(\S+)',
        multiLine: true,
      ).firstMatch(pubspec)!;
      final String declared = version.group(1)!;
      final String name = declared.split('+').first;
      final String build = declared.split('+')[1];
      expect(
        AppConfig.appVersion,
        '$name ($build)',
        reason:
            'pubspec.yaml declares `$declared` and the chip must not disagree. '
            'Bump the version and this goes red until `AppConfig.appVersion` moves.',
      );
    });
  });

  group('the failure notice', () {
    testWidgets('a failed write puts the notice on screen', (
      WidgetTester tester,
    ) async {
      final SettingsHarness harness = settingsHarness(loadImmediately: false);
      final SettingsCubit cubit = SettingsCubit(
        getSettings: GetSettings(harness.repository),
        updateSettings: const UpdateSettings(_SaveFailingRepository()),
      );
      addTearDown(cubit.close);

      await pumpSettings(tester, cubit: cubit);
      expect(
        find.text(strings.settingsPreferencesUnavailable),
        findsNothing,
        reason: 'nothing has failed yet, so nothing is claimed',
      );

      await tester.tap(find.byType(EvaToggle).first);
      await pumpSettingsFrames(tester, 4);

      expect(cubit.state.status, SettingsStatus.failed);
      expect(find.text(strings.settingsPreferencesUnavailable), findsOneWidget);
    });

    testWidgets('and it is not the repository\'s message', (
      WidgetTester tester,
    ) async {
      final SettingsCubit cubit = SettingsCubit(
        getSettings: const GetSettings(
          FailingSettingsRepository(
            Failure(
              kind: FailureKind.storage,
              message: 'the preferences could not be reached',
            ),
          ),
        ),
        updateSettings: const UpdateSettings(
          FailingSettingsRepository(
            Failure(kind: FailureKind.storage, message: 'the store is gone'),
          ),
        ),
      );
      addTearDown(cubit.close);

      await pumpSettings(tester, cubit: cubit);
      await pumpSettingsFrames(tester, 4);

      expect(
        find.textContaining('the preferences could not be reached'),
        findsNothing,
        reason:
            'the repository message is a developer string. Asserted by content and '
            'not by equality so it goes red for ANY exception text, not only the '
            'one this fixture happens to use.',
      );
      expect(find.text(strings.settingsPreferencesUnavailable), findsOneWidget);
    });
  });
}

Future<void> _tapRestore(WidgetTester tester) async {
  final Finder title = find.text(AppLocalizationsEn().settingsRestoreDefaults);
  await tester.ensureVisible(title);
  await tester.pump();
  await tester.tap(title);

  await tester.pump();
  await tester.pump();
}

const UserSettings _storedAwayFromTheDefaults = UserSettings(
  reach: 100,
  glow: 40,
  shaderEnabled: false,
);

SettingsCubit _cubitThatFailsToWrite() => SettingsCubit(
  getSettings: const GetSettings(
    _FixedSettingsRepository(_storedAwayFromTheDefaults),
  ),
  updateSettings: const UpdateSettings(_SaveFailingRepository()),
);

final class _FixedSettingsRepository implements SettingsRepository {
  const _FixedSettingsRepository(this.settings);

  final UserSettings settings;

  @override
  Future<Result<UserSettings>> load() async =>
      Result<UserSettings>.right(settings);

  @override
  Future<Result<UserSettings>> save(UserSettings settings) async =>
      Result<UserSettings>.left(_SaveFailingRepository.failure);
}

final class _SaveFailingRepository implements SettingsRepository {
  const _SaveFailingRepository();

  static const Failure failure = Failure(
    kind: FailureKind.storage,
    message: 'the store refused the write',
  );

  @override
  Future<Result<UserSettings>> load() async =>
      Result<UserSettings>.left(failure);

  @override
  Future<Result<UserSettings>> save(UserSettings settings) async =>
      Result<UserSettings>.left(failure);
}
