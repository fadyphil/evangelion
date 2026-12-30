import 'dart:ui' show Tristate;

import 'package:evangelion/core/common/failure.dart';
import 'package:evangelion/core/domain/entities/app_theme_mode.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/core/domain/entities/user_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/get_settings.dart';
import 'package:evangelion/features/settings/domain/usecases/update_settings.dart';
import 'package:evangelion/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:evangelion/features/settings/presentation/settings_l10n.dart';
import 'package:evangelion/l10n/app_localizations_ar.dart';
import 'package:evangelion/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../support/design_system_harness.dart';
import '../../../../support/settings_harness.dart';

void main() {
  final AppLocalizationsEn en = AppLocalizationsEn();
  final AppLocalizationsAr ar = AppLocalizationsAr();

  group('every control has an accessible name', () {
    testWidgets('every activatable node on the screen is named', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester);

      final List<SemanticsData> activatable = _activatable(tester);
      expect(
        activatable,
        hasLength(greaterThan(40)),
        reason:
            'the screen has twenty-nine controls and a back button, so a walk that '
            'found fewer than forty activatable nodes has seen less than the screen '
            'has. An empty list would make every assertion below vacuously true.',
      );
      for (final SemanticsData node in activatable) {
        expect(
          node.label.trim(),
          isNotEmpty,
          reason:
              'an activatable node with no accessible name. §14\'s first row. '
              'actions=${node.actions}',
        );
      }

      handle.dispose();
    });

    testWidgets('and the same on the Arabic arm, in the reader\'s own script', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester, locale: const Locale('ar'));

      for (final SemanticsData node in _activatable(tester)) {
        expect(
          node.label.trim(),
          isNotEmpty,
          reason: 'the same sweep, in Arabic',
        );

        if (_untranslatedSegmentLabels.contains(node.label.trim())) continue;
        expect(
          node.label,
          isNot(matches(RegExp('[A-Za-z]'))),
          reason:
              'the node "${node.label}" carries Latin script on the Arabic arm. '
              'Only the seven untranslated segment labels may, and they are '
              'listed in this file.',
        );
      }

      handle.dispose();
    });

    testWidgets('and in the failed state, whose notice adds a control', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester, cubit: _unreachableStore());
      await pumpSettingsFrames(tester, 4);

      final List<SemanticsData> activatable = _activatable(tester);
      expect(activatable, isNotEmpty);
      for (final SemanticsData node in activatable) {
        expect(
          node.label.trim(),
          isNotEmpty,
          reason:
              'the notice added a button and a sentence, and one of them is a new '
              'control on this screen. §14\'s first row.',
        );
      }

      handle.dispose();
    });
  });

  group('no two activatable nodes share a name', () {
    testWidgets('on the English arm, no two carry the same name', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester);

      _expectNoDuplicateNames(tester);

      handle.dispose();
    });

    testWidgets('and on the Arabic arm', (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester, locale: const Locale('ar'));

      _expectNoDuplicateNames(tester);

      handle.dispose();
    });
  });

  group('the switches announce their state', () {
    testWidgets('each is named by its row and announces its position', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final SettingsCubit cubit = await pumpSettings(
        tester,
        stored: const UserSettings(
          shaderEnabled: false,
          multichromeMelt: true,
          rayCombing: false,
          whiteCores: false,
          dotVeil: true,
          breathGuide: false,
          vespersAutoDim: false,
          reducedMotion: true,
          calmMotion: true,
          haptics: false,
          veilWitnesses: true,
          showPodium: false,
        ),
      );
      final UserSettings settings = cubit.state.settings;

      final List<(String, bool Function(UserSettings))> switches =
          <(String, bool Function(UserSettings))>[
            (
              en.settingsDaylight,
              (UserSettings s) => s.themeMode == AppThemeMode.light,
            ),
            (en.settingsShaderEngine, (UserSettings s) => s.shaderEnabled),
            (en.settingsMultichromeMelt, (UserSettings s) => s.multichromeMelt),
            (en.settingsRayCombing, (UserSettings s) => s.rayCombing),
            (en.settingsWhiteCores, (UserSettings s) => s.whiteCores),
            (en.settingsDotVeil, (UserSettings s) => s.dotVeil),
            (en.settingsBreathGuide, (UserSettings s) => s.breathGuide),
            (en.settingsVespersAutoDim, (UserSettings s) => s.vespersAutoDim),
            (en.settingsReduceMotion, (UserSettings s) => s.reducedMotion),
            (en.settingsCalmMotion, (UserSettings s) => s.calmMotion),
            (en.settingsHaptics, (UserSettings s) => s.haptics),
            (en.settingsVeilWitnesses, (UserSettings s) => s.veilWitnesses),
            (en.settingsShowPodium, (UserSettings s) => s.showPodium),
          ];
      expect(
        switches,
        hasLength(16),
        reason: 'the screen has sixteen switches',
      );

      for (final (String title, bool Function(UserSettings) read) in switches) {
        final SemanticsData node = _named(tester, title);
        expect(
          node.label.trim(),
          title,
          reason:
              'a switch is named by its **row title in both arms** — a name that '
              'changes with the state is a state name, not a control name',
        );
        expect(
          node.flagsCollection.isToggled,
          read(settings) ? Tristate.isTrue : Tristate.isFalse,
          reason: 'the "$title" switch announces the position it is in',
        );
        expect(
          node.hasAction(SemanticsAction.tap),
          isTrue,
          reason: 'a switch a reader cannot flip is not a control',
        );
      }

      handle.dispose();
    });

    testWidgets('and on the Arabic arm the name is the Arabic title', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester, locale: const Locale('ar'));

      for (final SemanticsData node in _activatable(tester)) {
        if (node.flagsCollection.isToggled == Tristate.none) continue;
        expect(
          node.label,
          isNot(matches(RegExp('[A-Za-z]'))),
          reason:
              'the switch "${node.label}" is named in English on the Arabic arm. '
              'The name is the row\'s own title, and the row\'s title is Arabic '
              'there.',
        );
      }

      handle.dispose();
    });
  });

  group('the sliders are named, and announce their value', () {
    testWidgets('each is named by its row and announces its value', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      final SettingsCubit cubit = await pumpSettings(
        tester,
        stored: const UserSettings(
          reach: 60,
          glow: 80,
          touchGlow: 50,
          hue: 200,
          focusDelaySec: 8,
          selahLengthSec: 45,
        ),
      );
      final UserSettings settings = cubit.state.settings;

      final List<(String, int Function(UserSettings))> sliders =
          <(String, int Function(UserSettings))>[
            (en.settingsReach, (UserSettings s) => s.reach),
            (en.settingsBrightness, (UserSettings s) => s.glow),
            (en.settingsTouchGlow, (UserSettings s) => s.touchGlow),
            (en.settingsHue, (UserSettings s) => s.hue),
            (en.settingsFocusDelay, (UserSettings s) => s.focusDelaySec),
            (en.settingsSelahLength, (UserSettings s) => s.selahLengthSec),
          ];
      expect(sliders, hasLength(8), reason: 'the screen has eight sliders');

      for (final (String title, int Function(UserSettings) read) in sliders) {
        final SemanticsData node = _named(tester, title);
        expect(
          node.label.trim(),
          title,
          reason: 'the slider is named by its row',
        );
        expect(
          node.flagsCollection.isSlider,
          isTrue,
          reason: 'the "$title" control is announced as a slider',
        );
        expect(
          node.value,
          '${read(settings)}',
          reason:
              'the "$title" slider announces the number it is on, and the number '
              'is the raw value — the prototype paints none, so the client paints '
              'none and the announced value is the raw one',
        );
        expect(
          node.hasAction(SemanticsAction.increase) &&
              node.hasAction(SemanticsAction.decrease),
          isTrue,
          reason:
              'a slider is operated by increasing and decreasing it, not by '
              'pressing it. `controls_test.dart` asserts the same for the widget '
              'alone; this is the screen\'s composition of it.',
        );
      }

      handle.dispose();
    });

    testWidgets(
      'and a slider at the end of its range offers no action past it',
      (WidgetTester tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();

        await pumpSettings(tester, stored: const UserSettings(glow: 40));

        final SemanticsData node = _named(tester, en.settingsBrightness);
        expect(node.value, '40');
        expect(
          node.hasAction(SemanticsAction.decrease),
          isFalse,
          reason: 'there is nothing below 40 to go to',
        );
        expect(
          node.hasAction(SemanticsAction.increase),
          isTrue,
          reason: 'and there is plenty above it',
        );

        handle.dispose();
      },
    );

    testWidgets('and the stepped one announces multiples of its step', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester);

      final SemanticsData node = _named(tester, en.settingsSelahLength);
      expect(node.value, '60');
      expect(node.increasedValue, '65', reason: '`:684` — `step="5"`');
      expect(node.decreasedValue, '55', reason: '`:684` — `step="5"`');

      handle.dispose();
    });
  });

  group('the language control', () {
    testWidgets(
      'it is named, and the language in force is announced as selected',
      (WidgetTester tester) async {
        final SemanticsHandle handle = tester.ensureSemantics();
        await pumpSettings(tester);

        final SemanticsData track = _named(tester, en.settingsLanguageLabel);
        expect(
          track.hasAction(SemanticsAction.tap),
          isTrue,
          reason: 'the track is the control\'s single tab stop',
        );

        final SemanticsData english = _named(
          tester,
          en.languageLabelFor(ReadingLanguage.english),
        );
        final SemanticsData arabic = _named(
          tester,
          en.languageLabelFor(ReadingLanguage.arabic),
        );
        expect(
          english.flagsCollection.isSelected,
          Tristate.isTrue,
          reason:
              'the English arm is rendering in English, so the English option is '
              'the one in force. Without `selected` a screen reader cannot tell '
              'which of the two is in force.',
        );
        expect(arabic.flagsCollection.isSelected, Tristate.isFalse);
        expect(english.flagsCollection.isButton, isTrue);
        expect(arabic.flagsCollection.isButton, isTrue);

        handle.dispose();
      },
    );

    testWidgets('and on the Arabic arm both options are in Arabic', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester, locale: const Locale('ar'));

      final SemanticsData english = _named(
        tester,
        ar.languageLabelFor(ReadingLanguage.english),
      );
      final SemanticsData arabic = _named(
        tester,
        ar.languageLabelFor(ReadingLanguage.arabic),
      );
      expect(english.label, isNot(matches(RegExp('[A-Za-z]'))));
      expect(arabic.label, isNot(matches(RegExp('[A-Za-z]'))));
      expect(
        arabic.flagsCollection.isSelected,
        Tristate.isTrue,
        reason: 'the Arabic arm is rendering in Arabic',
      );
      expect(english.flagsCollection.isSelected, Tristate.isFalse);

      handle.dispose();
    });
  });

  group('the restore row', () {
    testWidgets('it is a button, named by its title', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester);

      final SemanticsData row = semanticsTree(tester).firstWhere(
        (SemanticsData node) =>
            node.label.startsWith(en.settingsRestoreDefaults),
      );
      expect(
        row.flagsCollection.isButton,
        isTrue,
        reason: 'the row is the control, so it is announced as one',
      );
      expect(row.hasAction(SemanticsAction.tap), isTrue);
      expect(
        row.label,
        startsWith(en.settingsRestoreDefaults),
        reason: 'the row is named by its title',
      );

      handle.dispose();
    });

    testWidgets('and the arrow it carries is not named on its own', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester);

      final Iterable<SemanticsData> arrows = semanticsTree(tester)
          .where((SemanticsData node) => node.label.trim() == '↺');
      expect(
        arrows,
        isEmpty,
        reason:
            'the arrow rides in the row\'s own name. A node of its own would be '
            'a glyph announced by itself, which is §14\'s "a decorative icon '
            'announced alone" shape.',
      );

      handle.dispose();
    });
  });

  group('the notice, and §14\'s four properties of an error', () {
    testWidgets('it is a live region, and the retry is its own control', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(tester, cubit: _unreachableStore());
      await pumpSettingsFrames(tester, 4);

      final List<SemanticsData> nodes = semanticsTree(tester);

      expect(
        nodes
            .where((SemanticsData node) => node.flagsCollection.isLiveRegion)
            .map((SemanticsData node) => node.label),
        contains(en.settingsPreferencesUnavailable),
        reason:
            'asserted on the label and not only on the flag, because a live '
            'region carrying nothing announces nothing',
      );

      final Iterable<SemanticsData> retry = nodes.where(
        (SemanticsData node) => node.label == en.settingsRetry,
      );
      expect(
        retry,
        hasLength(1),
        reason:
            'the retry is a control with its OWN name. Fused into the live region '
            'it would have no node of its own, and §14\'s first row is about '
            'controls rather than about announcements.',
      );
      expect(retry.single.flagsCollection.isButton, isTrue);

      handle.dispose();
    });

    testWidgets('and on the Arabic arm it is Arabic', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpSettings(
        tester,
        cubit: _unreachableStore(),
        locale: const Locale('ar'),
      );
      await pumpSettingsFrames(tester, 4);

      expect(find.text(ar.settingsPreferencesUnavailable), findsOneWidget);
      expect(find.bySemanticsLabel(ar.settingsRetry), findsOneWidget);
      expect(
        find.bySemanticsLabel(en.settingsRetry),
        findsNothing,
        reason: 'the English sentence must not survive into the Arabic arm',
      );

      handle.dispose();
    });
  });
}

const List<String> _untranslatedSegmentLabels = <String>[
  'dot',
  'star',
  'cross',
  'gem',
  'crown',
  'high',
  'full',
];

List<SemanticsData> _activatable(WidgetTester tester) => <SemanticsData>[
  for (final SemanticsData node in semanticsTree(tester))
    if (node.hasAction(SemanticsAction.tap) ||
        node.hasAction(SemanticsAction.increase) ||
        node.hasAction(SemanticsAction.decrease))
      node,
];

SemanticsData _named(WidgetTester tester, String label) {
  final Iterable<SemanticsData> found = semanticsTree(tester)
      .where((SemanticsData node) => node.label.trim() == label);
  expect(
    found,
    hasLength(1),
    reason:
        'exactly one node is named "$label". More than one is §14\'s duplicate-name '
        'defect, and none is an unnamed control.',
  );
  return found.single;
}

void _expectNoDuplicateNames(WidgetTester tester) {
  final Map<String, int> counts = <String, int>{};
  for (final SemanticsData node in _activatable(tester)) {
    final String label = node.label.trim();
    counts[label] = (counts[label] ?? 0) + 1;
  }
  final List<String> duplicates = <String>[
    for (final MapEntry<String, int> entry in counts.entries)
      if (entry.value > 1) '${entry.key} (${entry.value} nodes)',
  ];
  expect(
    duplicates,
    isEmpty,
    reason:
        'one string describing two activatable nodes is §14\'s duplicate-name '
        'defect, and the reader cannot tell which control they are on:\n'
        '${duplicates.join('\n')}',
  );
}

SettingsCubit _unreachableStore() {
  const Failure failure = Failure(
    kind: FailureKind.storage,
    message:
        'the preferences could not be reached: '
        'MissingPluginException(No implementation found)',
  );
  final SettingsCubit cubit = SettingsCubit(
    getSettings: const GetSettings(FailingSettingsRepository(failure)),
    updateSettings: const UpdateSettings(FailingSettingsRepository(failure)),
  );
  addTearDown(cubit.close);
  return cubit;
}
