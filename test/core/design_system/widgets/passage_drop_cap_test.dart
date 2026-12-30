import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/design_system_harness.dart';

const TextStyle _body = TextStyle(
  fontFamily: 'EBGaramond',
  fontSize: 19,
  height: 1.8,
);

/// Keys the paragraph so it can be addressed exactly.
///
/// `find.byType(RichText)` is not usable: a `Text` builds a `RichText` internally,
/// so the cap inside the `WidgetSpan` contributes a second one and every
/// position, size and golden assertion silently measures the *letter* rather than
/// the paragraph.
const Key _paragraphKey = ValueKey<String>('drop-cap-paragraph');

Widget _paragraph(
  PassageDropCap cap, {
  String rest = 'n the beginning was the Word.',
}) => evaAmbientHarness(
  child: SizedBox(
    width: 340,
    height: 240,
    child: Center(
      child: RepaintBoundary(
        key: _paragraphKey,
        child: cap.paragraph(rest: rest, bodyStyle: _body),
      ),
    ),
  ),
);

/// The drop cap's own glyph inside [widget].
Finder _capIn(Finder widget) =>
    find.descendant(of: widget, matching: find.byType(Text));

/// The widget on its own — `build()`, not `paragraph()` — in a fixed box.
///
/// The `_paragraphKey` boundary is reused deliberately: the finder is what the
/// RTL test addresses, and one key means one place to change if the arrangement
/// moves.
Widget _bare({required String letter, required TextDirection direction}) =>
    evaAmbientHarness(
      child: SizedBox(
        width: 340,
        height: 240,
        child: Center(
          child: RepaintBoundary(
            key: _paragraphKey,
            child: DefaultTextStyle(
              style: _body,
              child: PassageDropCap(letter: letter, direction: direction),
            ),
          ),
        ),
      ),
    );

void main() {
  group('geometry — the inventory\'s signature', () {
    test('the letter is required and there is no default', () {
      // `04-widget-inventory.md:277-284` — `required this.letter`.
      const PassageDropCap cap = PassageDropCap(letter: 'I');
      expect(cap.letter, 'I');
    });

    test('it defaults to English and three lines', () {
      const PassageDropCap cap = PassageDropCap(letter: 'I');
      expect(cap.direction, TextDirection.ltr);
      expect(cap.lines, 3);
    });

    test('the line height is the prototype\'s scripture 19px on 1.8', () {
      expect(PassageDropCap.lineHeight, 1.8);
    });

    test('a three-line cap is about three lines tall', () {
      const PassageDropCap cap = PassageDropCap(letter: 'I');
      // `lines * lineHeight * bodyFontSize` is the em box the cap must span; the
      // glyph is sized to fill it, so dividing by the cap-height ratio is the
      // font size that does it.
      expect(cap.fontSizeFor(19), closeTo(3 * 1.8 * 19 / 0.7, 1e-9));
      expect(
        cap.fontSizeFor(19) * PassageDropCap.capHeightRatio,
        closeTo(3 * 1.8 * 19, 1e-9),
      );
    });

    test('the cap height ratio is a serif\'s, published and not folklore', () {
      expect(PassageDropCap.capHeightRatio, 0.7);
    });

    // Task 4.2 Decision 5: `:172` is NOT adopted for the size. Both halves of
    // "not adopted" are pinned, because "we left it alone" is the one claim in
    // this file that a later reader would most want to undo.
    test('and NOT `redesign.html:172`\'s 56px / line-height .82', () {
      // `:172` is `font-size:56px; line-height:.82`. This widget derives its size
      // from its body instead, so a 3-line cap over a 19px body is 146.57. Tuning
      // the ratio means reading it on a screen, and there is no `.vline` anywhere
      // in `redesign.html` — `/reading` does not exist in the prototype at all.
      // Phase 5.3 owns it.
      expect(PassageDropCap.lineHeight, 1.8);
      expect(PassageDropCap.lineHeight, isNot(0.82));
      expect(const PassageDropCap(letter: 'I').fontSizeFor(19), isNot(56.0));
      expect(
        const PassageDropCap(letter: 'I').fontSizeFor(19),
        closeTo(3 * 1.8 * 19 / 0.7, 1e-9),
      );
    });

    test('four lines is taller than three', () {
      expect(
        const PassageDropCap(letter: 'I', lines: 4).fontSizeFor(19),
        greaterThan(const PassageDropCap(letter: 'I').fontSizeFor(19)),
      );
    });

    test('the width grows with the letter count', () {
      expect(
        const PassageDropCap(letter: 'II').widthFor(19),
        greaterThan(const PassageDropCap(letter: 'I').widthFor(19)),
      );
    });
  });

  group('the span', () {
    test('is a WidgetSpan aligned on the alphabetic baseline', () {
      final InlineSpan span = const PassageDropCap(letter: 'I').span(_body);
      expect(span, isA<WidgetSpan>());
      final WidgetSpan widgetSpan = span as WidgetSpan;
      expect(widgetSpan.alignment, PlaceholderAlignment.baseline);
      expect(widgetSpan.baseline, TextBaseline.alphabetic);
    });

    test('the child carries the scripture family and the scaled size', () {
      final WidgetSpan span =
          const PassageDropCap(letter: 'I').span(_body) as WidgetSpan;
      final Text child = span.child as Text;
      expect(child.data, 'I');
      expect(child.style!.fontFamily, EvaTypography.scriptureFamily);
      expect(child.style!.fontSize, closeTo(146.57, 0.01));
    });

    test('an explicit colour wins over the inherited one', () {
      final WidgetSpan span = PassageDropCap(
        letter: 'I',
        color: const EvaColors.dark().ember,
      ).span(_body) as WidgetSpan;
      expect((span.child as Text).style!.color, const EvaColors.dark().ember);
    });

    test('without one the body colour is inherited', () {
      final WidgetSpan span = const PassageDropCap(
        letter: 'I',
      ).span(_body.copyWith(color: const EvaColors.dark().ink)) as WidgetSpan;
      expect((span.child as Text).style!.color, const EvaColors.dark().ink);
    });
  });

  group('the halo — `redesign.html:172`, adopted', () {
    // The one thing this file takes from `:172`. `:172` writes
    // `text-shadow: 0 0 26px rgba(232,176,75,.6)` — zero offset, a 26px blur,
    // and the gold at 60%.
    test('is one zero-offset 26px shadow at 0.6', () {
      final TextStyle style = const PassageDropCap(letter: 'I').capStyle(_body);
      expect(style.shadows, hasLength(1));
      final Shadow shadow = style.shadows!.single;
      expect(shadow.offset, Offset.zero, reason: '`:172` — `0 0 26px`');
      expect(shadow.blurRadius, 26.0);
      expect(shadow.color.a, closeTo(0.6, 1e-9));
      expect(PassageDropCap.capShadowBlur, 26.0);
      expect(PassageDropCap.capShadowAlpha, 0.6);
    });

    test('and the colour is `rgba(232,176,75)` — in BOTH modes', () {
      // `:172` writes `rgba(232,176,75,…)`, and `:76` overrides **only
      // `color`** in light mode (`.screen[data-mode=light] .vline.drop::first-letter
      // {color:#9A7B19}`). Nothing overrides the `text-shadow`, so the halo is
      // `#E8B04B` on a dark canvas and on a light one alike — which is
      // [EvaColors.dark]'s `ember`, and is why reading a *dark* token here is the
      // transcription rather than a shortcut.
      final Shadow shadow = const PassageDropCap(letter: 'I')
          .capStyle(_body)
          .shadows!
          .single;
      expect(
        shadow.color.toARGB32(),
        const EvaColors.dark().ember.withValues(alpha: 0.6).toARGB32(),
      );
      expect(
        shadow.color.toARGB32() & 0x00FFFFFF,
        const EvaColors.dark().ember.toARGB32() & 0x00FFFFFF,
        reason:
            'and it is NOT the light palette\'s ember: `:76` re-hued the letter '
            'and deliberately left the halo alone',
      );
    });

    testWidgets('it reaches the rendered glyph, not just the style object', (
      WidgetTester tester,
    ) async {
      // A style property is not a painted shadow. `Text` resolves
      // `TextStyle.shadows` inside `TextPainter`, so the assertion is that a
      // pumped widget carries a style with the shadow — and the golden beside
      // it is what actually shows the blur.
      await tester.pumpWidget(_bare(letter: 'I', direction: TextDirection.ltr));
      final Text glyph = tester.widget<Text>(_capIn(find.byKey(_paragraphKey)));
      expect(glyph.style!.shadows, PassageDropCap.capShadow);
      expect(tester.takeException(), isNull);
    });
  });

  group('the ink is `emberInk`, not `ember` — decision 153', () {
    // `:172` writes one name, `var(--gold)`, for the letter. This client has two:
    // `ember` fills and `emberInk` writes. A 56px letter is text at every size
    // WCAG recognises, so it is the writing half — and on the light palette the
    // two are a factor of four apart in luminance.
    test('a caller that passes `emberInk` gets `emberInk`', () {
      for (final EvaColors colors in const <EvaColors>[
        EvaColors.dark(),
        EvaColors.light(),
      ]) {
        final WidgetSpan span = PassageDropCap(
          letter: 'I',
          color: colors.emberInk,
        ).span(_body) as WidgetSpan;
        expect((span.child as Text).style!.color, colors.emberInk);
      }
    });

    test('and the two names differ where it matters — the light palette', () {
      // In dark they are the same value by design (decision 153's own note), so
      // asserting only `isNot` would pass against a palette that had collapsed
      // back to one name.
      expect(
        const EvaColors.light().emberInk,
        isNot(const EvaColors.light().ember),
      );
      expect(const EvaColors.dark().emberInk, const EvaColors.dark().ember);
    });
  });

  group('D6 — the direction, and which half actually does the work', () {
    // `WidgetSpan` has NO `textDirection` in this SDK. A placeholder is laid out
    // by the PARAGRAPH's direction and by the child's own `Text.textDirection` —
    // but the second of those cannot move a pixel for a one-character glyph, and
    // this group says so rather than implying the two are equal.

    test('the glyph is HANDED the direction — a wiring assertion, not a pixel', (
      // This reads the field back off the constructed span. It fails if someone
      // deletes `textDirection:` — and it would pass if the glyph were painted
      // wrongly, because a one-character `Text` lays out identically under either
      // direction. The observable half is asserted further down, on the
      // paragraph's `textDirection` and on where the glyph actually lands.
    ) {
      final WidgetSpan rtl = const PassageDropCap(
        letter: 'ا',
        direction: TextDirection.rtl,
      ).span(_body) as WidgetSpan;
      expect((rtl.child as Text).textDirection, TextDirection.rtl);

      final WidgetSpan ltr =
          const PassageDropCap(letter: 'I').span(_body) as WidgetSpan;
      expect((ltr.child as Text).textDirection, TextDirection.ltr);
    });

    test(
      'the paragraph carries the direction too — this is the half that matters',
      () {
        expect(
          const PassageDropCap(
            letter: 'I',
            direction: TextDirection.rtl,
          ).paragraph(rest: 'x', bodyStyle: _body).textDirection,
          TextDirection.rtl,
        );
        expect(
          const PassageDropCap(letter: 'I')
              .paragraph(rest: 'x', bodyStyle: _body)
              .textDirection,
          TextDirection.ltr,
        );
      },
    );

    testWidgets('the cap opens the paragraph on the leading side', (
      WidgetTester tester,
    ) async {
      // THE RTL ASSERTION. Not "the two goldens differ" — the cap's own x
      // position inside the same-width box, which is the thing that is wrong in
      // every Arabic passage if the direction is dropped.
      await tester.pumpWidget(_paragraph(const PassageDropCap(letter: 'I')));
      final Finder ltrBox = find.byKey(_paragraphKey);
      final double ltrCapLeft = tester.getTopLeft(_capIn(ltrBox)).dx;
      final double ltrParagraphLeft = tester.getTopLeft(ltrBox).dx;

      await tester.pumpWidget(
        _paragraph(
          const PassageDropCap(letter: 'I', direction: TextDirection.rtl),
        ),
      );
      final Finder rtlBox = find.byKey(_paragraphKey);
      final double rtlCapLeft = tester.getTopLeft(_capIn(rtlBox)).dx;
      final double rtlParagraphLeft = tester.getTopLeft(rtlBox).dx;

      expect(
        ltrCapLeft,
        closeTo(ltrParagraphLeft, 1.0),
        reason: 'an English passage opens on the left',
      );
      expect(
        rtlCapLeft,
        greaterThan(ltrCapLeft + 50),
        reason:
            'an Arabic passage opens on the right — this is the assertion '
            'that would fail if the direction were dropped',
      );
      expect(rtlParagraphLeft, closeTo(ltrParagraphLeft, 0.01));
    });

    // `redesign.html:141` is `[dir=rtl] .vline.drop::first-letter{all:unset}` —
    // the prototype *removes* the cap in Arabic rather than mirroring it. Task
    // 4.2 Decision 5 keeps the capability and records the divergence, so this is
    // the test that says the removal has not happened.
    testWidgets(
      'RTL still MIRRORS the cap — `:141`\'s `all:unset` is recorded, '
      'not implemented',
      (WidgetTester tester) async {
        expect(const PassageDropCap(letter: 'I').direction, TextDirection.ltr);
        expect(
          const PassageDropCap(
            letter: 'I',
            direction: TextDirection.rtl,
          ).direction,
          TextDirection.rtl,
          reason:
              'removing a capability is a behaviour change, and this batch is scoped '
              'to paint. Phase 5.3 owns the decision \u2014 and `today_reading_panel` '
              'reaches `paragraph()` only on the English arm, so `:141` describes a '
              'screen this client does not have yet',
        );
        await tester.pumpWidget(
          _paragraph(
            const PassageDropCap(letter: 'I', direction: TextDirection.rtl),
          ),
        );
        await tester.pump();
        expect(_capIn(find.byKey(_paragraphKey)), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('both directions fit the same column', (
      WidgetTester tester,
    ) async {
      // RTL is a layout direction, not a different width: the reading column is
      // the same in both, so the paragraph must occupy the same box.
      await tester.pumpWidget(_paragraph(const PassageDropCap(letter: 'I')));
      final Size ltr = tester.getSize(find.byKey(_paragraphKey));
      await tester.pumpWidget(
        _paragraph(
          const PassageDropCap(letter: 'I', direction: TextDirection.rtl),
        ),
      );
      final Size rtl = tester.getSize(find.byKey(_paragraphKey));
      expect(rtl.width, closeTo(ltr.width, 0.01));
      expect(rtl.height, closeTo(ltr.height, 0.01));
    });

    testWidgets('neither direction overflows its box', (
      WidgetTester tester,
    ) async {
      for (final TextDirection direction in TextDirection.values) {
        await tester.pumpWidget(
          _paragraph(
            PassageDropCap(letter: 'I', direction: direction),
            rest: 'n the beginning was the Word, and the Word was with God.',
          ),
        );
        expect(tester.takeException(), isNull, reason: direction.name);
      }
    });

    testWidgets('a 1.22x text scale is passed through, not reset', (
      WidgetTester tester,
    ) async {
      // §14 requires the app to scale to 1.22x without overflowing, and a drop
      // cap is the first thing that would overflow.
      await tester.pumpWidget(
        evaAmbientHarness(
          child: SizedBox(
            width: 340,
            height: 240,
            child: Center(
              child: const PassageDropCap(letter: 'I').paragraph(
                rest: 'n the beginning was the Word.',
                bodyStyle: _body,
                textScaler: const TextScaler.linear(1.22),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the BARE widget is direction-INsensitive, and that is measured', (
      WidgetTester tester,
    ) async {
      // M8, and the finding survives but not the fix that was proposed for it.
      // The review asked for "a `testWidgets` pumping `PassageDropCap(letter:
      // 'ا', direction: TextDirection.rtl)` bare and asserting the glyph lands
      // right-aligned". That assertion cannot exist, and the reason is worth
      // recording rather than working around.
      //
      // `build()` wraps the span in its own `RichText` with no `rest` after it.
      // A `RichText` sizes itself to its content, so that content is one glyph:
      // the boundary and the glyph occupy the *same* rect, and a box with
      // nothing beside it has no leading or trailing edge to align to. Measured
      // with `letter: 'ا'`, both directions give
      // `Rect.fromLTRB(363.4, 226.5, 436.6, 373.5)` — identical to four decimal
      // places.
      //
      // Consequently `build()`'s `textDirection` is unobservable in the same way
      // the glyph's is, and hard-wiring it to `ltr` is green. Asserting the
      // absence of that difference is the honest form: it passes today, it fails
      // if the widget ever gains trailing content that *would* make direction
      // matter, and it cannot pretend to be a guarantee it is not.
      await tester.pumpWidget(_bare(letter: 'ا', direction: TextDirection.ltr));
      await tester.pump();
      final Rect ltrGlyph = tester.getRect(_capIn(find.byKey(_paragraphKey)));

      await tester.pumpWidget(_bare(letter: 'ا', direction: TextDirection.rtl));
      await tester.pump();
      final Rect rtlGlyph = tester.getRect(_capIn(find.byKey(_paragraphKey)));

      expect(rtlGlyph.left, closeTo(ltrGlyph.left, 0.5));
      expect(rtlGlyph.top, closeTo(ltrGlyph.top, 0.5));
      expect(rtlGlyph.right, closeTo(ltrGlyph.right, 0.5));
      expect(rtlGlyph.bottom, closeTo(ltrGlyph.bottom, 0.5));
      expect(
        tester.getRect(find.byKey(_paragraphKey)).width,
        closeTo(ltrGlyph.width, 0.5),
        reason:
            'the boundary is tight around the glyph, which is *why* there is no '
            'axis to align against — if a `rest` span is ever added here this '
            'goes red and the direction becomes observable',
      );
    });

    testWidgets('and it still renders without throwing in either direction', (
      WidgetTester tester,
    ) async {
      for (final TextDirection direction in TextDirection.values) {
        await tester.pumpWidget(_bare(letter: 'I', direction: direction));
        await tester.pump();
        expect(tester.takeException(), isNull, reason: direction.name);
        expect(_capIn(find.byKey(_paragraphKey)), findsOneWidget);
      }
    });
  });

  group('goldens', () {
    for (final (String label, TextDirection direction)
        in <(String, TextDirection)>[
          ('ltr', TextDirection.ltr),
          ('rtl', TextDirection.rtl),
        ]) {
      testWidgets('paragraph on $label', (WidgetTester tester) async {
        tester.view.physicalSize = const Size(340, 200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          _paragraph(PassageDropCap(letter: 'I', direction: direction)),
        );
        await tester.pump();
        await expectLater(
          find.byKey(_paragraphKey),
          matchesGoldenFile('goldens/passage_drop_cap_$label.png'),
        );
      });
    }

    testWidgets('the bare widget on dark', (WidgetTester tester) async {
      await tester.pumpWidget(
        evaAmbientHarness(
          child: const RepaintBoundary(
            key: _paragraphKey,
            child: Center(
              child: DefaultTextStyle(
                style: _body,
                child: PassageDropCap(letter: 'I'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await expectLater(
        find.byKey(_paragraphKey),
        matchesGoldenFile('goldens/passage_drop_cap_bare.png'),
      );
    });
  });
}
