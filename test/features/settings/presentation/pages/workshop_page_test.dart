import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/get_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/update_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_state.dart';
import 'package:evangelion/features/settings/presentation/widgets/workshop_restore_toast.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../support/settings_harness.dart';

void main() {
  final AppLocalizationsEn strings = AppLocalizationsEn();

  group('the Workshop screen', () {
    testWidgets('it shows the seven group headers', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      for (final String label in <String>[
        strings.settingsWsLang,
        strings.settingsThemeGroup,
        strings.settingsWsLight,
        strings.settingsRitualGroup,
        strings.settingsCommunionGroup,
        strings.settingsAbout,
      ]) {
        expect(
          find.text(label.toUpperCase()),
          findsOneWidget,
          reason: 'the group header "$label"',
        );
      }
    });

    testWidgets('its title is the Workshop', (WidgetTester tester) async {
      await pumpSettings(tester);

      expect(find.text(strings.settingsTitle), findsOneWidget);
    });

    testWidgets('the preview line reads the arm\'s scripture', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      expect(find.text('The Lord is my shepherd…'), findsOneWidget);
    });
  });

  group('the Daylight toggle', () {
    testWidgets('a stored `system` renders the switch off', (
      WidgetTester tester,
    ) async {
      await pumpSettings(
        tester,
        stored: const UserSettings(themeMode: AppThemeMode.system),
      );

      final SemanticsData node = _toggleNode(tester);
      expect(node.flagsCollection.isToggled.toBoolOrNull(), isFalse);
    });

    testWidgets('a stored `system` is left alone until it is touched', (
      WidgetTester tester,
    ) async {
      final SettingsCubit cubit = await pumpSettings(
        tester,
        stored: const UserSettings(themeMode: AppThemeMode.system),
      );

      expect(cubit.state.settings.themeMode, AppThemeMode.system);
    });

    testWidgets('turning it on writes `light`', (WidgetTester tester) async {
      final SettingsCubit cubit = await pumpSettings(tester);

      await tester.tap(find.byType(EvaToggle).first);
      await tester.pump();

      expect(cubit.state.settings.themeMode, AppThemeMode.light);
    });

    testWidgets('turning it off writes `dark`', (WidgetTester tester) async {
      final SettingsCubit cubit = await pumpSettings(
        tester,
        stored: const UserSettings(themeMode: AppThemeMode.light),
      );

      await tester.tap(find.byType(EvaToggle).first);
      await tester.pump();

      expect(cubit.state.settings.themeMode, AppThemeMode.dark);
    });
  });

  group('the rows write', () {
    testWidgets('the curtain shape segment writes the shape', (
      WidgetTester tester,
    ) async {
      final SettingsCubit cubit = await pumpSettings(tester);

      await tester.ensureVisible(find.text('SHAFTS'));
      await tester.tap(find.text('SHAFTS'));
      await tester.pump();

      expect(cubit.state.settings.curtainShape, CurtainShape.shafts);
    });

    testWidgets('the untranslated segment labels are painted', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      expect(find.text('DOT'), findsOneWidget);
      expect(find.text('GEM'), findsOneWidget);
      expect(find.text('CROWN'), findsOneWidget);
      expect(find.text('FULL'), findsOneWidget);
    });

    testWidgets('the language segment writes the language', (
      WidgetTester tester,
    ) async {
      final SettingsCubit cubit = await pumpSettings(tester);

      await tester.tap(find.text('ARABIC'));
      await tester.pump();

      expect(cubit.state.settings.language, ReadingLanguage.arabic);
    });

    testWidgets('the Arabic-named option is drawn in Amiri', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      expect(_styleOf(tester, find.text('ARABIC')).fontFamily, 'Amiri');

      expect(
        _styleOf(tester, find.text('ENGLISH')).fontFamily,
        'JetBrainsMono',
      );
    });
  });

  group('every row writes', () {
    final List<(String, bool Function(UserSettings))> switches =
        <(String, bool Function(UserSettings))>[
          ('Aurora engine', (UserSettings s) => s.shaderEnabled),
          ('Multichrome melt', (UserSettings s) => s.multichromeMelt),
          ('Ray combing', (UserSettings s) => s.rayCombing),
          ('White cores', (UserSettings s) => s.whiteCores),
          ('Dot veil', (UserSettings s) => s.dotVeil),
          ('Breath guide', (UserSettings s) => s.breathGuide),
          ('Vespers auto-dim', (UserSettings s) => s.vespersAutoDim),
          ('Reduce motion', (UserSettings s) => s.reducedMotion),
          ('Calm motion', (UserSettings s) => s.calmMotion),
          ('Haptics', (UserSettings s) => s.haptics),
          ('Veil witnesses', (UserSettings s) => s.veilWitnesses),
          ('Show podium', (UserSettings s) => s.showPodium),
        ];

    testWidgets('the fifteen switches all write', (WidgetTester tester) async {
      final SettingsCubit cubit = await pumpSettings(tester);

      for (final (String title, bool Function(UserSettings) read) in switches) {
        final bool before = read(cubit.state.settings);
        await _tapSwitch(tester, title);
        expect(
          read(cubit.state.settings),
          isNot(before),
          reason: 'the "$title" switch',
        );
      }
    });

    final List<(String, int Function(UserSettings))> sliders =
        <(String, int Function(UserSettings))>[
          ('Reach', (UserSettings s) => s.reach),
          ('Brightness', (UserSettings s) => s.glow),
          ('Touch glow', (UserSettings s) => s.touchGlow),
          ('Hue', (UserSettings s) => s.hue),
          ('Focus delay', (UserSettings s) => s.focusDelaySec),
          ('Selah length', (UserSettings s) => s.selahLengthSec),
        ];

    testWidgets('the eight sliders all write', (WidgetTester tester) async {
      final SettingsCubit cubit = await pumpSettings(tester);

      for (final (String title, int Function(UserSettings) read) in sliders) {
        final int before = read(cubit.state.settings);
        await _dragSlider(tester, title);
        expect(
          read(cubit.state.settings),
          isNot(before),
          reason: 'the "$title" slider',
        );
      }
    });

    testWidgets('the curtain shape segment writes', (
      WidgetTester tester,
    ) async {
      final SettingsCubit cubit = await pumpSettings(tester);

      await _tapSegment(tester, 'Curtain shape', 'BOTTOM');
      expect(cubit.state.settings.curtainShape, CurtainShape.bottom);
    });

    testWidgets('the type size stepper writes', (WidgetTester tester) async {
      final SettingsCubit cubit = await pumpSettings(tester);

      await _ensureVisible(tester, find.text('Type size'));

      await tester.tap(
        find
            .descendant(
              of: find.byType(FontSizeStepper),
              matching: find.byType(IconActionButton),
            )
            .last,
      );
      await tester.pump();

      expect(cubit.state.settings.fontStep, isNot(3));
    });
  });

  group('the failure notice', () {
    testWidgets(
      'a failed read puts the notice on screen and keeps the groups',
      (WidgetTester tester) async {
        const Failure failure = Failure(
          kind: FailureKind.storage,
          message: 'the preferences could not be reached',
        );
        final SettingsCubit cubit = SettingsCubit(
          getSettings: const GetSettings(FailingSettingsRepository(failure)),
          updateSettings: const UpdateSettings(
            FailingSettingsRepository(failure),
          ),
        );
        addTearDown(cubit.close);

        await pumpSettings(tester, cubit: cubit);
        await pumpSettingsFrames(tester, 4);

        expect(cubit.state.status, SettingsStatus.failed);
        expect(
          find.text(strings.settingsPreferencesUnavailable),
          findsOneWidget,
        );

        expect(
          find.text(strings.settingsWsLight.toUpperCase()),
          findsOneWidget,
        );
      },
    );
  });

  group('the restore action', () {
    testWidgets('it restores the light workshop', (WidgetTester tester) async {
      final SettingsCubit cubit = await pumpSettings(
        tester,
        stored: const UserSettings(shaderEnabled: false, reach: 100),
      );

      await tester.ensureVisible(find.text(strings.settingsRestoreDefaults));
      await tester.tap(find.text(strings.settingsRestoreDefaults));
      await tester.pump();

      expect(cubit.state.settings.shaderEnabled, isTrue);
      expect(cubit.state.settings.reach, 42);
    });

    testWidgets('it raises the confirmation toast', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      expect(find.byType(WorkshopRestoreToast), findsNothing);

      await tester.ensureVisible(find.text(strings.settingsRestoreDefaults));
      await tester.tap(find.text(strings.settingsRestoreDefaults));
      await tester.pump();

      expect(find.byType(WorkshopRestoreToast), findsOneWidget);
      expect(find.text(strings.settingsRestored), findsOneWidget);
    });

    testWidgets('the toast goes away after 1800ms', (
      WidgetTester tester,
    ) async {
      await pumpSettings(tester);

      await tester.ensureVisible(find.text(strings.settingsRestoreDefaults));
      await tester.tap(find.text(strings.settingsRestoreDefaults));
      await tester.pump();
      expect(find.byType(WorkshopRestoreToast), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 1800));
      await tester.pump();

      expect(find.byType(WorkshopRestoreToast), findsNothing);
    });
  });
}

Future<void> _tapSwitch(WidgetTester tester, String title) async {
  final Finder row = find.ancestor(
    of: find.text(title),
    matching: find.byType(SettingsTile),
  );
  await _ensureVisible(tester, find.text(title));
  await tester.tap(find.descendant(of: row, matching: find.byType(EvaToggle)));
  await tester.pump();
}

Future<void> _dragSlider(WidgetTester tester, String title) async {
  final Finder row = find.ancestor(
    of: find.text(title),
    matching: find.byType(SettingsTile),
  );
  await _ensureVisible(tester, find.text(title));
  await tester.drag(
    find.descendant(of: row, matching: find.byType(EvaRangeSlider)),

    const Offset(60, 0),
  );
  await tester.pump();
}

Future<void> _tapSegment(
  WidgetTester tester,
  String title,
  String label,
) async {
  final Finder row = find.ancestor(
    of: find.text(title),
    matching: find.byType(SettingsTile),
  );
  await _ensureVisible(tester, find.text(title));
  await tester.tap(find.descendant(of: row, matching: find.text(label)));
  await tester.pump();
}

Future<void> _ensureVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
}

TextStyle _styleOf(WidgetTester tester, Finder finder) {
  final Text text = tester.widget<Text>(finder);
  final BuildContext context = tester.element(finder);
  return DefaultTextStyle.of(context).style.merge(text.style);
}

SemanticsData _toggleNode(WidgetTester tester) =>
    tester.getSemantics(find.byType(EvaToggle).first).getSemanticsData();
