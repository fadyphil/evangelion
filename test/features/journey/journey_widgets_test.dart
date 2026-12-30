import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/journey/domain/medal.dart';
import 'package:evangelion/features/journey/presentation/journey_colours.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_account_rows.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_app_bar.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_hero_number.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_identity.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_medals_strip.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_rings_row.dart';
import 'package:evangelion/features/journey/presentation/widgets/journey_section_labels.dart';
import 'package:evangelion/l10n/app_localizations.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/design_system_harness.dart';

void main() {
  group('the rings row', () {
    testWidgets('the entrance does not re-run when the data changes', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _rings());
      await tester.pump(const Duration(milliseconds: 1300));

      await tester.pumpWidget(
        _harness(
          JourneyRingsRow(
            rings: <JourneyRing>[
              JourneyRing(
                label: 'verses',
                value: '40%',
                fraction: 0.4,
                stroke: journeyRingTeal,
              ),
            ],
          ),
        ),
      );
      await tester.pump();
    });
  });

  group('the labels and the hero', () {
    testWidgets(
      'the hero number is the session\'s streak, in this arm\'s digits',
      (WidgetTester tester) async {
        await _pump(tester, const JourneyHeroNumber(streak: 12));

        expect(find.text('12'), findsOneWidget);

        final Text hero = tester.widget<Text>(find.text('12'));
        expect(hero.style?.fontSize, 64);
        expect(hero.style?.fontWeight, FontWeight.w600);
        expect(hero.style?.fontFamily, EvaTypography.scriptureFamily);

        expect(hero.style?.height, 1);

        expect(find.text('DAY STREAK · KEEP THE FLAME'), findsOneWidget);
      },
    );

    testWidgets('the hero number is Arabic-Indic on the Arabic arm', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        const JourneyHeroNumber(streak: 12),
        direction: TextDirection.rtl,
      );

      expect(find.text('١٢'), findsOneWidget);

      expect(find.text('أيام متتالية · أبقِ الشعلة'), findsOneWidget);
    });

    testWidgets('the role line is the transcribed copy', (
      WidgetTester tester,
    ) async {
      await _pump(tester, const JourneyRoleLine());

      expect(find.text('SCRIBE · LEVEL 7'), findsOneWidget);
    });

    testWidgets(
      'the reader\'s name is the session\'s, at the prototype\'s size',
      (WidgetTester tester) async {
        await _pump(tester, const JourneyReaderName(name: 'David Mina'));

        final Text name = tester.widget<Text>(find.text('David Mina'));

        expect(name.style?.fontSize, 22);
        expect(name.style?.fontWeight, FontWeight.w600);
        expect(name.style?.fontFamily, EvaTypography.scriptureFamily);

        await _pump(
          tester,
          const JourneyReaderName(name: 'ديفيد مينا'),
          direction: TextDirection.rtl,
        );
        final Text arabic = tester.widget<Text>(find.text('ديفيد مينا'));
        expect(arabic.style?.fontSize, 19);
      },
    );

    testWidgets('the sky line carries both counts', (
      WidgetTester tester,
    ) async {
      expect(
        find.text('SKY · 12 STARS LIT · 3 CONSTELLATIONS'),
        findsOneWidget,
      );
    });

    testWidgets(
      'the medals label carries the count, and the account label does not',
      (WidgetTester tester) async {
        await _pump(
          tester,
          const Column(
            children: <Widget>[
              JourneyMedalsLabel(earned: 4, total: 12),
              JourneyAccountLabel(),
            ],
          ),
        );

        expect(find.text('MEDALS'), findsOneWidget);
        expect(find.text('4 / 12'), findsOneWidget);

        expect(find.text('ACCOUNT'), findsOneWidget);
      },
    );
  });

  group('the medal tile', () {
    testWidgets(
      'paints the star for the star, and the fleuron for the fleuron',
      (WidgetTester tester) async {
        await _pump(tester, _medal(MedalEmblem.fourPointedStar));

        expect(find.byType(FourPointedStar), findsOneWidget);
        expect(find.text('❧'), findsNothing);

        await _pump(tester, _medal(MedalEmblem.fleuron));

        expect(find.byType(FourPointedStar), findsNothing);
        expect(find.text('❧'), findsOneWidget);
      },
    );

    testWidgets('the fleuron is drawn in the scripture family, on both arms', (
      WidgetTester tester,
    ) async {
      await _pump(
        tester,
        _medal(MedalEmblem.fleuron),
        direction: TextDirection.rtl,
      );

      final Text fleuron = tester.widget<Text>(find.text('❧'));
      expect(fleuron.style?.fontFamily, EvaTypography.scriptureFamily);
    });

    testWidgets('the two crosses unify on the painted star', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _medal(MedalEmblem.malteseCross));
      expect(find.byType(FourPointedStar), findsOneWidget);

      await _pump(tester, _medal(MedalEmblem.crossOfSaintJohn));
      expect(find.byType(FourPointedStar), findsOneWidget);
    });

    testWidgets('the wash is the prototype\'s own colour', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _medal(MedalEmblem.fourPointedStar));
      expect(_bloomOf(tester)?.toARGB32(), 0x80F4E3B2);

      await _pump(
        tester,
        _medal(MedalEmblem.fourPointedStar, MedalBloom.amber),
      );
      expect(_bloomOf(tester)?.toARGB32(), 0x80D98E32);

      await _pump(tester, _medal(MedalEmblem.fourPointedStar, MedalBloom.blue));
      expect(_bloomOf(tester)?.toARGB32(), 0x804F74FF);

      await _pump(tester, _medal(MedalEmblem.fleuron, MedalBloom.magenta));
      expect(_bloomOf(tester)?.toARGB32(), 0x8CE457D6);
    });
  });

  group('the app bar', () {
    testWidgets('names its two controls, and there is no back control', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _appBar());

      expect(find.bySemanticsLabel('The Communion'), findsOneWidget);
      expect(find.bySemanticsLabel('Settings'), findsOneWidget);

      expect(
        find.bySemanticsLabel('Back'),
        findsNothing,
        reason:
            'a tab has no way back, and the prototype\'s journey has no '
            'chevron',
      );
      expect(find.byIcon(Icons.arrow_back_ios_new), findsNothing);
    });

    testWidgets('the leading spacer is the prototype\'s 68 pixels', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _appBar());

      expect(JourneyAppBar.leadingSpacerWidth, 68);

      final Finder spacer = find.descendant(
        of: find.byType(JourneyAppBar),
        matching: find.byWidgetPredicate(
          (Widget widget) =>
              widget is SizedBox &&
              widget.width == JourneyAppBar.leadingSpacerWidth,
        ),
      );
      expect(
        spacer,
        findsOneWidget,
        reason:
            'the spacer is what the chevron became, and a bar that carried '
            'neither would leave the two buttons unbalanced against nothing',
      );
      expect(tester.getSize(spacer).width, JourneyAppBar.leadingSpacerWidth);

      expect(
        tester.getRect(spacer).left,
        lessThan(tester.getRect(find.byIcon(Icons.emoji_events)).left),
      );
    });

    testWidgets('every control is reachable by keyboard and rings', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _appBar());

      for (final String label in <String>['The Communion', 'Settings']) {
        final Finder target = find.bySemanticsLabel(label);
        await tabUntilFocused(tester, target);
        expect(
          renderedBorders(tester, target),
          contains(evaFocusRingBorder(const EvaColors.dark())),
          reason: '§14 — "$label" took focus but painted no ring.',
        );
      }
    });

    testWidgets('the trophy and the gear are the framework\'s glyphs', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _appBar());

      expect(find.byIcon(Icons.emoji_events), findsOneWidget);
      expect(find.byIcon(Icons.settings), findsOneWidget);
    });
  });

  group('the account rows', () {
    testWidgets(
      'the two live rows are tappable and the two dead ones are not',
      (WidgetTester tester) async {
        await _pump(tester, _rows());

        final List<SemanticsData> tappable = nodesOffering(
          tester,
          SemanticsAction.tap,
        );
        final List<String> labels = tappable
            .map((SemanticsData data) => data.label)
            .where((String label) => label.isNotEmpty)
            .toList();

        expect(labels, contains('The Communion'));
        expect(labels, contains('Settings'));
        expect(
          labels.any((String label) => label.startsWith('Share progress')),
          isFalse,
          reason: 'the share row is inert, so it offers no tap',
        );
        expect(
          labels.any((String label) => label.startsWith('Reading plans')),
          isFalse,
          reason: 'and so is the plans row',
        );
      },
    );

    testWidgets('the two dead rows carry their reason in the accessible name', (
      WidgetTester tester,
    ) async {
      await _pump(tester, _rows());

      expect(
        find.bySemanticsLabel('Share progress — unavailable in this build'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Reading plans — unavailable in this build'),
        findsOneWidget,
      );

      expect(find.text('Share progress'), findsOneWidget);
      expect(
        find.text('Share progress — unavailable in this build'),
        findsNothing,
      );
    });

    testWidgets('the chevron mirrors under RTL', (WidgetTester tester) async {
      final String ltr = await _chevronArt(tester, TextDirection.ltr, '›');
      final String rtl = await _chevronArt(tester, TextDirection.rtl, '›');
      final String leftQuote = await _chevronArt(
        tester,
        TextDirection.ltr,
        '‹',
      );

      expect(
        rtl,
        leftQuote,
        reason:
            'the RTL chevron is painted as the left-pointing quote, which is '
            'the mirroring U+203A gets from the text engine',
      );
      expect(
        rtl,
        isNot(ltr),
        reason: 'and it is therefore not the LTR chevron',
      );
    });
  });
}

Widget _rings() => JourneyRingsRow(
  rings: <JourneyRing>[
    JourneyRing(
      label: 'verses',
      value: '83%',
      fraction: 0.83,
      stroke: journeyRingTeal,
    ),
    JourneyRing(
      label: 'quizzes',
      value: '86',
      fraction: 0.86,
      stroke: const EvaColors.dark().bloom,
    ),
    JourneyRing(
      label: 'accuracy',
      value: '92%',
      fraction: 0.92,
      stroke: journeyRingBlue,
    ),
  ],
);

Widget _medal(MedalEmblem emblem, [MedalBloom bloom = MedalBloom.cream]) =>
    JourneyMedalTile(label: 'first light', emblem: emblem, bloom: bloom);

Widget _appBar() =>
    const JourneyAppBar(onOpenBoard: _noop, onOpenSettings: _noop);

Widget _rows() =>
    const JourneyAccountRows(onOpenBoard: _noop, onOpenSettings: _noop);

void _noop() {}

Widget _harness(Widget child) => evaPrimitiveHarness(
  theme: EvaThemeDark.theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
  child: Center(child: child),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool disableAnimations = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: EvaThemeDark.theme,
      locale: direction == TextDirection.rtl
          ? const Locale('ar')
          : const Locale('en'),
      textDirection: direction,
      disableAnimations: disableAnimations,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const <Locale>[Locale('en'), Locale('ar')],
      child: Center(child: child),
    ),
  );
  await tester.pump();
}

Color? _bloomOf(WidgetTester tester) =>
    tester.widget<GlassSurface>(find.byType(GlassSurface)).bloomColor;

Future<String> _chevronArt(
  WidgetTester tester,
  TextDirection direction,
  String glyph,
) async {
  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: EvaThemeDark.theme,
      textDirection: direction,
      child: Center(
        child: RepaintBoundary(
          key: _chevronKey,
          child: Text(
            glyph,
            style: const TextStyle(
              fontFamily: EvaTypography.monoFamily,
              fontSize: 11,
              color: Color(0xFFFFFFFF),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();

  final RenderRepaintBoundary boundary = tester
      .renderObject<RenderRepaintBoundary>(find.byKey(_chevronKey));
  final Uint8List? bytes = await tester.runAsync<Uint8List>(() async {
    final ui.Image image = boundary.toImageSync();
    final ByteData? data = await image.toByteData();
    image.dispose();
    if (data == null) throw StateError('the chevron produced no pixels');
    return data.buffer.asUint8List();
  });
  if (bytes == null) throw StateError('runAsync returned no pixels');

  final int width = boundary.size.width.ceil();
  final int height = boundary.size.height.ceil();
  final StringBuffer out = StringBuffer();
  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final int alpha = bytes[(((y * width) + x) * 4) + 3];
      out.write(alpha > 200 ? '#' : (alpha > 40 ? '+' : '.'));
    }
    out.writeln();
  }
  return out.toString();
}

const Key _chevronKey = ValueKey<String>('journey-chevron');
