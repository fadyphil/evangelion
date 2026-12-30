library;

import 'dart:io';

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/journey/domain/medal.dart';
import 'package:evangelion/features/journey/presentation/journey_colours.dart';
import 'package:evangelion/features/journey/presentation/journey_l10n.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_account_rows.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_app_bar.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_hero_number.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_identity.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_medals_strip.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_orb.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_rings_row.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_section_labels.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:evangelion/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/design_system_harness.dart';
import '../../support/project_import_graph.dart';

const double _screenWidth = 390;

const double _scrollGutter = 14;

const double _contentWidth = _screenWidth - 2 * _scrollGutter;

const double _medalsStripWidth =
    4 * JourneyMedalsStrip.medalSize +
    3 * JourneyMedalsStrip.gap +
    2 * JourneyMedalsStrip.paddingHorizontal;

const double _orbGlowRoom = 64;

const double _heroGlowRoom = 56;

const Key _orbKey = Key('journey_orb_surface');
const Key _nameKey = Key('journey_reader_name_surface');
const Key _roleKey = Key('journey_role_line_surface');
const Key _heroKey = Key('journey_hero_number_surface');
const Key _ringsKey = Key('journey_rings_row_surface');
const Key _medalsLabelKey = Key('journey_medals_label_surface');
const Key _medalsStripKey = Key('journey_medals_strip_surface');
const Key _accountLabelKey = Key('journey_account_label_surface');
const Key _accountRowsKey = Key('journey_account_rows_surface');
const Key _appBarKey = Key('journey_app_bar_surface');

const List<String> _subjects = <String>[
  'journey_orb',
  'journey_reader_name',
  'journey_role_line',
  'journey_hero_number',
  'journey_rings_row',
  'journey_sky_line',
  'journey_medals_label',
  'journey_medals_strip',
  'journey_account_label',
  'journey_account_rows',
  'journey_app_bar',
];

Widget _surface({required Key key, required Widget child}) => Align(
  alignment: Alignment.topCenter,
  child: RepaintBoundary(
    key: key,
    child: Builder(
      builder: (BuildContext context) {
        final ThemeData theme = Theme.of(context);
        return ColoredBox(
          color: theme.scaffoldBackgroundColor,
          child: DefaultTextStyle(
            style: theme.textTheme.bodyMedium!,
            child: child,
          ),
        );
      },
    ),
  ),
);

Future<void> _capture(
  WidgetTester tester, {
  required ThemeData theme,
  required Key key,
  required Widget child,
  required String file,
  double width = _screenWidth,
  Duration? settle,
}) async {
  tester.view.physicalSize = Size(width, 700);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: theme,

      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
      child: _surface(key: key, child: child),
    ),
  );
  if (settle != null) {
    await tester.pump(settle);
    await tester.pump();
  } else {
    await tester.pump();
  }
  await expectLater(find.byKey(key), matchesGoldenFile('goldens/$file'));
}

const String _monogram = 'M';

const String _readerName = 'Mariam Hanna';

void _noop() {}

void main() {
  group('the orb golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _orbKey,

          child: const Padding(
            padding: EdgeInsets.all(_orbGlowRoom),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: JourneyOrb(
                monogram: _monogram,
                semanticLabel: _readerName,
              ),
            ),
          ),
          file: 'journey_orb_$label.png',
        );
      });
    }
  });

  group('the reader-name golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _nameKey,
          child: const SizedBox(
            width: _contentWidth,
            child: JourneyReaderName(name: _readerName),
          ),
          file: 'journey_reader_name_$label.png',
        );
      });
    }
  });

  group('the role-line golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _roleKey,
          child: const SizedBox(width: _contentWidth, child: JourneyRoleLine()),
          file: 'journey_role_line_$label.png',
        );
      });
    }
  });

  group('the hero-number golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _heroKey,

          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: _heroGlowRoom),
            child: SizedBox(
              width: _contentWidth,
              child: JourneyHeroNumber(streak: 12),
            ),
          ),
          file: 'journey_hero_number_$label.png',
        );
      });
    }
  });

  group('the rings-row golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _ringsKey,

          child: Builder(
            builder: (BuildContext context) {
              final EvaColors colors = context.colors;
              final AppLocalizations strings = context.l10n;
              final List<Color> strokes = journeyRingStrokes(colors);
              return SizedBox(
                width: _contentWidth,
                child: JourneyRingsRow(
                  rings: <JourneyRing>[
                    JourneyRing(
                      label: strings.journeyRingVerses,
                      value: journeyPercent(strings, 0.83),
                      fraction: 0.83,
                      stroke: strokes[0],
                    ),
                    JourneyRing(
                      label: strings.journeyRingQuizzes,
                      value: strings.digits(86),
                      fraction: 0.86,
                      stroke: strokes[1],
                    ),
                    JourneyRing(
                      label: strings.journeyRingAccuracy,
                      value: journeyPercent(strings, 0.92),
                      fraction: 0.92,
                      stroke: strokes[2],
                    ),
                  ],
                ),
              );
            },
          ),

          settle: const Duration(milliseconds: 1400),
          file: 'journey_rings_row_$label.png',
        );
      });
    }
  });

  group('the medals-label golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _medalsLabelKey,

          child: const SizedBox(
            width: _contentWidth,
            child: JourneyMedalsLabel(earned: 4, total: 12),
          ),
          file: 'journey_medals_label_$label.png',
        );
      });
    }
  });

  group('the medals-strip golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _medalsStripKey,

          child: Builder(
            builder: (BuildContext context) {
              final AppLocalizations strings = context.l10n;
              return SizedBox(
                width: _medalsStripWidth,
                child: JourneyMedalsStrip(
                  tiles: <JourneyMedalTile>[
                    for (final Medal medal in Medal.values)
                      JourneyMedalTile(
                        label: medal.label(strings),
                        emblem: medal.emblem,
                        bloom: medal.bloom,
                      ),
                  ],
                ),
              );
            },
          ),

          width: _medalsStripWidth,
          file: 'journey_medals_strip_$label.png',
        );
      });
    }
  });

  group('the account-label golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _accountLabelKey,
          child: const SizedBox(
            width: _contentWidth,
            child: JourneyAccountLabel(),
          ),
          file: 'journey_account_label_$label.png',
        );
      });
    }
  });

  group('the account-rows golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _accountRowsKey,

          child: SizedBox(
            width: _contentWidth,
            child: JourneyAccountRows(
              onOpenBoard: () {},
              onOpenSettings: () {},
            ),
          ),
          file: 'journey_account_rows_$label.png',
        );
      });
    }
  });

  group('the app-bar golden', () {
    for (final (String label, ThemeData theme) in kEvaThemes) {
      testWidgets('golden on $label', (WidgetTester tester) async {
        await _capture(
          tester,
          theme: theme,
          key: _appBarKey,

          child: const SizedBox(
            width: _screenWidth,
            child: JourneyAppBar(onOpenBoard: _noop, onOpenSettings: _noop),
          ),
          file: 'journey_app_bar_$label.png',
        );
      });
    }
  });

  group('the golden files themselves', () {
    test('every subject has a dark and a light pair on disk', () {
      final Directory dir = Directory.fromUri(
        packageRoot.uri.resolve('test/features/journey/goldens'),
      );
      expect(
        dir.existsSync(),
        isTrue,
        reason:
            'the goldens directory does not exist, so the walk below would find '
            'nothing and "every subject has a pair" would be vacuously true.',
      );

      final List<String> missing = <String>[];
      for (final String subject in _subjects) {
        for (final String theme in <String>['dark', 'light']) {
          final File file = File.fromUri(
            dir.uri.resolve('${subject}_$theme.png'),
          );
          if (!file.existsSync()) {
            missing.add('${file.path} is missing');
          }
        }
      }
      expect(
        missing,
        isEmpty,
        reason:
            'a subject with no pair is a subject nothing pins. The pairs gate in '
            '`test/golden_pairs_test.dart` checks that a `_dark.png` has a '
            '`_light.png` sibling, but it cannot see a subject that was never '
            'captured at all.\n${missing.join('\n')}',
      );
    });
  });
}
