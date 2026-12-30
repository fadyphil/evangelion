import 'dart:ui' as ui;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// `material.dart` re-exports `SemanticsAction` and `SemanticsData` but not
// reliably — `SemanticsData` reaches `flutter_test` callers only through
// `rendering.dart`, and `SemanticsAction` not at all. Every suite that asserts on
// a node's *action* would otherwise need an import the ones that assert only on
// flags do not, which is exactly the duplication `semanticsOf` below exists to
// avoid. Re-exported here so the §14 gates can say `SemanticsAction.tap` without
// any of them growing an import.
export 'package:flutter/semantics.dart'
    show SemanticsAction, SemanticsData, SemanticsFlags;

/// The viewport every ambient golden and pixel test is captured at.
///
/// Fixed, because a golden is only reproducible if the surface is. The default
/// test surface is 800x600 logical at devicePixelRatio 3, which is neither a
/// phone nor the size the prototype was drawn at; **390×844 is the
/// prototype's own device frame** (`eva/redesign.html:43` —
/// `.device{width:390px;height:844px;…}`), so a surface pinned to it shows
/// what the prototype showed.
///
/// The old reason for the number — the window `ORB_CONFIGS` positioned its
/// orbs for — died with the orbs, and the number stayed because the
/// prototype's *screen* is still the reference.
const Size kAmbientSurface = Size(390, 844);

/// Pins the test surface and restores the framework's defaults afterwards.
///
/// `addTearDown` rather than a `setUp`: a test that overrides the view and does
/// not restore it makes every *later* test in the file non-deterministic, which
/// looks exactly like a flaky golden and gets "fixed" by re-recording.
void useAmbientSurface(WidgetTester tester, {Size size = kAmbientSurface}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Wraps [child] in the composition the app root builds.
///
/// `NeuralMotionScope` above `MaterialApp` is the arrangement §13.2 mandates and
/// `lib/app/app.dart` now installs. It is reproduced here rather than reached
/// for through `EvangelionApp` so a test can pass a tier and a theme without the
/// app's own opinions getting in the way.
///
/// [animationsEnabled] is passed through **explicitly**, so the scope never
/// falls back to its default. The default now reads the platform's
/// `disableAnimations`, which would make every ambient test in the suite
/// depend on the host's accessibility setting — a test that passes on one
/// machine and paints nothing on another, which reads exactly like a broken
/// golden. `neural_motion_test.dart` drives the default directly.
/// A budget that **does not budget** — every tick notifies.
///
/// **And it is what a golden wants.** The ambient's budget decides *which
/// tick* a frame is captured on, and a golden captures a **design** — so a
/// budgeted scope would make the captured twinkle phase depend on the budget
/// rather than on the design.
const AmbientTickBudget kNoAmbientBudget = AmbientTickBudget(
  paintEveryNTick: 1,
  notifyEveryNTick: 1,
);

Widget evaAmbientHarness({
  required Widget child,
  ThemeData? theme,
  bool animationsEnabled = true,
  bool disableAnimations = false,
  Locale locale = const Locale('en'),
  // **The ambient's budget, and a caller may pass one.**
  //
  // **`null` resolves it from the platform's display**, which is what the app
  // does. A **golden** passes [kNoAmbientBudget] instead, because a golden
  // captures a *design* and the budget decides *which tick* the design is
  // captured on — so a budgeted scope would make the captured phase depend on
  // the budget rather than on the design.
  AmbientTickBudget? budget,
}) => NeuralMotionScope(
  animationsEnabled: animationsEnabled,
  budget: budget,
  // ## THE FIXED HOUR, AND WHY IT IS **FIXED**
  //
  // The ambient's target carries the vespers factor
  // (`eva/redesign.html:890` — `const vesp=vespersOn&&isNight()?0.78:1;`), so
  // a scene built on the real wall clock would paint a **different aurora at
  // 22:00** than at 09:00 — and any golden of the ambient is captured through
  // this harness. The hour it was captured at is now a fact about the harness
  // and not about the night the suite ran.
  //
  // **09:30 is outside the vespers window**, so an ambient captured here is
  // captured at the prototype's plain ambient.
  now: () => DateTime(2026, 10, 3, 9, 30),
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? EvaThemeDark.theme,
    locale: locale,
    localizationsDelegates: const <LocalizationsDelegate<Object>>[
      DefaultMaterialLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    home: Builder(
      builder: (BuildContext context) => MediaQuery(
        // Injected rather than toggled through
        // `platformDispatcher.accessibilityFeaturesTestValue`, so the reduced-
        // motion path is exercised through the same `MediaQuery` a device sets
        // and not through a test-only channel into the framework.
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: child,
      ),
    ),
  ),
);

/// The key of the harness's own `RepaintBoundary` around the ambient.
///
/// **A key rather than a positional finder**, because `MaterialApp`, `Scaffold`
/// and `Stack` all insert `RepaintBoundary`s of their own, and "the first one
/// in the tree" would silently start capturing a different layer the day any of
/// them does. The key names the one the harness built, so the probe cannot be
/// pointed at the wrong thing.
const Key kAmbientBoundaryKey = Key('eva.ambient.boundary');

/// A `LumenBackground` filling its parent, the way `NeuralScaffold` will.
///
/// ## THE HARNESS'S OWN `RepaintBoundary`, AND WHY IT IS NOT DECORATION
///
/// The ambient's two shapes do not agree on their tree. The **aurora** is a
/// `RepaintBoundary` around a `CustomPaint`; the **fallback** is a bare
/// `ColoredBox` with no boundary anywhere near it. A probe that looked for a
/// boundary *inside* the background would find one when the aurora paints and
/// **nothing at all** when the fallback does — and the fallback is the half
/// the pixel probe most has to reach, because it is the flat canvas every
/// reduced-motion reader sees.
///
/// So the harness owns the boundary, wraps both shapes in it, and finds it by
/// [kAmbientBoundaryKey].
///
/// The widget itself still sizes itself to nothing in the fallback case —
/// a background must not decide the page's layout — so every test still has
/// to give it a box, and doing that here means the ambient is captured
/// through one arrangement instead of an ad-hoc `Stack` per suite.
Widget ambientBackground({LumenShaderTier? tier}) => Stack(
  children: <Widget>[
    Positioned.fill(
      child: RepaintBoundary(
        key: kAmbientBoundaryKey,
        child: LumenBackground(tier: tier),
      ),
    ),
  ],
);

/// The raw RGBA bytes of the ambient's own layer.
///
/// ## WHY `toImageSync` AND NOT `toImage`
///
/// `RenderRepaintBoundary.toImage` returns a `Future` that resolves after the
/// *next* frame — it schedules one and waits for it. `flutter_test` runs the test
/// body inside a fake async zone where that frame never arrives, so the await
/// does not fail: it hangs, and the test dies at the ten-minute timeout with
/// nothing in the output to explain why. That is exactly what happened here on
/// the first attempt, across 19 tests at a cost of three hours of wall clock.
///
/// `toImageSync` asks for the pixels already sitting in the layer and hands back
/// an `ui.Image` directly, so no frame is needed. `toByteData` still crosses into
/// the engine, so that half stays inside `runAsync`, which steps out of the fake
/// zone for the duration.
///
/// The render object is fetched *before* `runAsync` on purpose: reading the
/// element tree inside it is fine, but it must not be the thing being measured.
///
/// ## AND IT READS **BOTH** SHAPES
///
/// The harness's boundary wraps the whole ambient, so the same probe reads the
/// aurora's shader output and the fallback's flat canvas. That is the point of
/// the wrapper: the two are compared against each other in
/// `lumen_background_test.dart`, and a probe that could only see one of them
/// could not make that comparison.
Future<Uint8List> backgroundPixels(WidgetTester tester) async {
  final RenderRepaintBoundary boundary = tester
      .renderObject<RenderRepaintBoundary>(_ambientBoundary(tester));
  final Uint8List? bytes = await tester.runAsync<Uint8List>(() async {
    final ui.Image image = boundary.toImageSync();
    final ByteData? data = await image.toByteData();
    image.dispose();
    if (data == null) {
      throw StateError('the ambient layer produced no pixels');
    }
    return data.buffer.asUint8List();
  });
  if (bytes == null) {
    throw StateError('runAsync returned no pixels');
  }
  return bytes;
}

/// The harness's own `RepaintBoundary` around the ambient.
Finder _ambientBoundary(WidgetTester tester) => find.byKey(kAmbientBoundaryKey);

/// The viewport §14's text-scaling requirement is stated at: 320px wide.
///
/// `09-quality-gates.md` §14 — "text scales to 1.22× without overflow at 320px
/// width". Both numbers come from there and neither is negotiated.
const Size kNarrowSurface = Size(320, 568);

/// The text scale §14 names, as a plain double for readability at call sites.
const double kEvaRequiredTextScale = 1.22;

/// ## THE THREE SURFACES `08-build-phases.md`'s PHASE 10 VERIFY LINE NAMES
///
/// *"the app renders correctly at 320×568, 390×844, and 430×932"* — and all three
/// numbers were **already declared** before Phase 10, which is why the gap was never
/// a missing constant. They were three separate answers to three separate questions:
///
/// | constant | size | what it was for |
/// | --- | --- | --- |
/// | `kNarrowSurface` | 320×568 | §14's overflow requirement, "text scales to 1.22× without overflow at 320px width" |
/// | `kAmbientSurface` | 390×844 | the ambient — the prototype's own device frame (`eva/redesign.html:43`) |
/// | `kGeometrySurface` | 430×932 | `/reading`'s and `/quiz`'s geometry suites — a width wide enough that the superseded prototype's own numbers can be compared without a wrap |
///
/// So the three screens each had **one** viewport asserted against it, and no
/// viewport had all six. `viewport_matrix_test.dart` is what turns three constants
/// into a matrix, and it is the phase's verify line rather than a new property.
///
/// [kNarrowSurface] and [kAmbientSurface] are here; `kGeometrySurface` lives in
/// `reading_harness.dart` because §13.2's geometry is measured with it.
///
/// **Why the matrix is six screens by three sizes and not one screen by three.** The
/// three numbers are the whole of "renders correctly" as a *reader* experiences it,
/// and a screen that overflows at 320 but is never mounted at 320 has not been
/// checked. Before Phase 10 `/login` and `/settings` were only ever pumped at 320,
/// `/` only at 320, and `/result` and `/quiz` only at 430 — so `/result` had never
/// been rendered at the width §14 names.
const Size kPhase10Narrowest = kNarrowSurface;
const Size kPhase10Middle = kAmbientSurface;

/// Asserts that nothing overflowed the surface, and that the screen is actually there.
///
/// ## WHY THIS EXISTS RATHER THAN BEING SPELLED IN THE CALLER, AND WHY IT IS NOT
/// ## VACUOUS
///
/// **`testWidgets` does not fail on overflow.** `RenderFlex` paints the
/// yellow-and-black banner and *reports* it — `paintOverflowIndicator` calls
/// `_reportOverflow`, which goes through `FlutterError.reportError` — so the
/// diagnostic reaches `testWidgets`' own collector and surfaces as a **pending
/// exception**. A test that renders three sizes and asserts nothing about it is a
/// green test about nothing, and this repository has four recorded cases of exactly
/// that shape.
///
/// **Drained in a loop, not one `takeException()`.** `takeException` removes one
/// pending exception per call, so a single call can hide the second overflow on a
/// page that has two. Collecting them all means the failure message names every
/// offending widget rather than the first.
///
/// **The anti-vacuity half is a parameter and not optional.** A screen that rendered
/// nothing cannot overflow, so "no exception" over an empty tree is trivially true.
/// [somethingRendered] must find at least one widget, and the callers pass the
/// screen's own landmark rather than `find.byType(Scaffold)`, which every page has.
///
/// ## AND THE FIVE EXISTING PRIVATE COPIES ARE **DELIBERATELY NOT** MIGRATED
///
/// `reading_text_scale_test.dart`, `result_text_scale_test.dart`,
/// `quiz_text_scale_test.dart`, `home_text_scale_test.dart` and
/// `login_text_scale_test.dart` each hold a private `_expectNoOverflow`. They are
/// §14's overflow gates for **one screen each**, they predate this helper, and each
/// carries screen-specific extras — `reading_text_scale_test.dart`'s takes
/// `withPassage` so the failed state can assert the absence of a passage **and** its
/// CTA. Editing five suites to call one helper is a refactor this phase did not
/// measure, and §7's rule about two implementations of one invariant is about
/// *writing* a second copy, not about declining to unify five first-party ones.
///
/// [somethingRendered] is evaluated **before** [drainOverflowErrors], so a caller
/// whose landmark is missing gets that failure rather than a confusing one about an
/// exception from an unrelated cause.
void expectNoOverflow(
  WidgetTester tester, {
  required bool Function() somethingRendered,
  required String surface,
}) {
  expect(
    somethingRendered(),
    isTrue,
    reason:
        'nothing was rendered at $surface, so "no overflow" would be trivially true '
        'here. Assert the screen\'s own landmark — not `find.byType(Scaffold)`, '
        'which every page in the app has.',
  );

  final List<Object> overflows = drainOverflowErrors(tester);
  expect(
    overflows,
    isEmpty,
    reason:
        'something overflowed at $surface. `RenderFlex` reports overflow through '
        '`FlutterError.reportError` rather than throwing, so a render test that '
        'asserts nothing about it stays green — which is why this helper exists and '
        'why the negative control in `viewport_matrix_test.dart` plants a widget '
        'that overflows on purpose.',
  );
}

/// Every pending overflow [tester] is holding, and none left behind.
///
/// **A public function, not a private helper inside `expectNoOverflow`.** The
/// negative control needs the raw list to assert that a planted overflow is
/// *detected*, and asserting it is detected needs the same instrument the real
/// assertions use — a second, weaker check would not prove anything about the first.
List<Object> drainOverflowErrors(WidgetTester tester) {
  final List<Object> found = <Object>[];
  Object? pending = tester.takeException();
  while (pending != null) {
    found.add(pending);
    pending = tester.takeException();
  }
  return found;
}

/// Wraps [child] in the composition a Phase-3 primitive is pumped inside.
///
/// Narrower than [kAmbientSurface] and deliberately so: the ambient is captured
/// at the prototype's own 390-wide screen, while §14's overflow requirement is
/// at **320**. Using the ambient surface for a primitive golden would test the
/// wrong width and every overflow test would be passing for the wrong reason.
///
/// [textScale] is injected through [MediaQuery.textScalerOf], which is where a
/// device puts it — not through `MaterialApp.builder`.
///
/// This paragraph used to say `MaterialApp.builder` "is where Phase 5 will install
/// `evaScalerFor`". Two things are wrong with that, and both are load-bearing.
///
/// * **Phase 5 has landed** and installed nothing: `eva_theme.dart:50-57` says so
///   in its own words — "That builder line does **not** exist yet. `evaScalerFor`
///   is exported and tested but uninstalled, because its `step` argument belongs to
///   Phase 9's `settings_repository`." The phase was **9**, not 5.
/// * So this harness is not describing a plumbing gap. It is describing the
///   **correct** arrangement: the platform's own accessibility scaling is injected
///   through `MediaQuery`, and the reader's own preference is a separate mechanism
///   that does not exist yet. A test that installed the preference here would be
///   testing a scaler the app does not have.
Widget evaPrimitiveHarness({
  required Widget child,
  ThemeData? theme,
  double textScale = 1.0,
  bool disableAnimations = false,
  Locale locale = const Locale('en'),
  TextDirection textDirection = TextDirection.ltr,
  // Retained so a caller can pass it, but the surface is fixed by
  // [pumpPrimitive] instead — see that function for why a `SizedBox` in here
  // does not work.
  Size? size,
  bool ambientAnimations = false,
  Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates,
  List<Locale>? supportedLocales,
}) => NeuralMotionScope(
  // **The fixed hour**, for [evaAmbientHarness]'s reason: the ambient's target
  // carries the vespers factor and a golden must not depend on the night it
  // was captured on.
  now: () => DateTime(2026, 10, 3, 9, 30),
  // OFF by default, and that is not a shortcut. A primitive test never paints a
  // [LumenBackground], so the two shared clocks tick forever over nothing —
  // and a forever-ticking ticker makes `pumpAndSettle` time out, which silently
  // costs every test that wanted to settle a press animation. This is a
  // *different* switch from [disableAnimations]: that one is §14's reduced-motion
  // requirement and is passed through untouched.
  animationsEnabled: ambientAnimations,
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme ?? EvaThemeDark.theme,
    locale: locale,
    // The default pair supports **only** `en`, so an `ar` locale silently resolves
    // back to English — the exact failure `app_test.dart`'s localisation group
    // documents. A caller testing the Arabic arm therefore passes
    // `GlobalMaterialLocalizations.delegates`; see `pumpLogin` in
    // `login_harness.dart`, which is the one suite that does.
    localizationsDelegates:
        localizationsDelegates ??
        const <LocalizationsDelegate<Object>>[
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
    // `null` leaves MaterialApp's own default, which is `[Locale('en', 'US')]` — so
    // a caller passing `locale: Locale('ar')` without also listing `ar` gets it
    // resolved **back to `en_US`**, and the failure reads as "the widget ignored the
    // locale" rather than as a missing declaration. Both parameters are therefore
    // needed together, which is exactly what `app.dart` does.
    supportedLocales: supportedLocales ?? const <Locale>[Locale('en', 'US')],
    home: Builder(
      builder: (BuildContext context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
          textScaler: TextScaler.linear(textScale),
        ),
        child: Directionality(textDirection: textDirection, child: child),
      ),
    ),
  ),
);

/// Pumps [child] on a **320×568** surface at [textScale], and settles nothing.
///
/// ## WHY THE VIEW IS SIZED HERE AND NOT BY A `SizedBox`
///
/// The obvious arrangement — a `SizedBox(width: 320, …)` inside
/// `MaterialApp.home` — does not work, and it fails *quietly*: the widget under
/// test reports the full 800×600 test surface and every width assertion against
/// it is measuring the wrong number. A `SizedBox` is a `RenderConstrainedBox`,
/// and its size is its **child's** size, so a child that lays out against the
/// incoming constraints rather than its own intrinsic size simply fills the
/// screen. [useAmbientSurface] sets `tester.view.physicalSize`, which is the
/// mechanism Phase 2's goldens already use and which does pin the viewport.
///
/// [size] and [textScale] are both parameters because §14 names both numbers and
/// a caller should have to choose them, not inherit them by accident.
Future<void> pumpPrimitive(
  WidgetTester tester,
  Widget child, {
  ThemeData? theme,
  Size size = kNarrowSurface,
  double textScale = 1.0,
  bool disableAnimations = false,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    evaPrimitiveHarness(
      theme: theme,
      textScale: textScale,
      disableAnimations: disableAnimations,
      textDirection: textDirection,
      child: child,
    ),
  );
}

/// The theme under test, one per entry so no test body ever loops over themes.
///
/// The loop-out rule is not a style preference. `MaterialApp` installs an
/// `AnimatedTheme` that lerps a theme change over `kThemeAnimationDuration`,
/// and the single zero-duration `pump()` after `pumpWidget` does not advance it
/// — so two captures in one body wrote the first palette into the second file.
/// Phase 2 shipped two byte-identical "light" goldens that way. A list of themes
/// iterated by `testWidgets` gives one body per theme for free.
final List<(String, ThemeData)> kEvaThemes = <(String, ThemeData)>[
  ('dark', EvaThemeDark.theme),
  ('light', EvaThemeLight.theme),
];

/// Tabs until [finder] — or something inside it — holds primary focus.
///
/// The mechanical way to answer "can a keyboard reach this?" without adding a
/// test-only focus API to a production widget. Bounded rather than unbounded so a
/// control that is *never* reachable fails in a fixed number of steps instead of
/// hanging until the ten-minute timeout, which is what the first attempt at
/// this helper did.
Future<void> tabUntilFocused(
  WidgetTester tester,
  Finder finder, {
  int maxTabs = 12,
}) async {
  // ## TWO STOPS, NOT ONE, AND THE ORDER IS THE WHOLE POINT
  //
  // Stop 1 (kept) is the original weak check: *a* `Focus` under [finder] and the
  // *first* non-null node among them has focus. Stop 2 is the strict
  // `_primaryFocusIsInside`.
  //
  // The weak check is not removed, because it is the one that can return on a screen
  // where the focused node is published through a `Focus` widget that
  // `FocusManager.primaryFocus` does not name — and deleting a branch that some
  // existing caller silently depends on is exactly how a shared harness breaks a
  // suite it was not looking at. Both stops agree on every screen in this package
  // (verified by the fact that no test needs more than two tabs to pass).
  // ## AND WHY IT DOES **NOT** PUMP ONE MORE FRAME BEFORE RETURNING
  //
  // Tried, and it is wrong. `EvaFocusRing` paints from a `ListenableBuilder` on its own
  // node, so an extra frame "to let the ring catch up" reads like the fix. It is not:
  // in this package a frame with nothing focused inside the route's `FocusScope` is a
  // frame in which the scope re-asserts autofocus on its **first** focusable — which,
  // since Phase 9 gave `/`'s avatar a callback, is the avatar. So the extra pump moves
  // focus back *off* the panel, and the caller measures a focused-looking control with
  // no ring. The one pump per Tab in the loop is the correct number: the frame in which
  // focus lands is also the frame in which the ring is painted (verified: Tab 1 puts
  // `primaryFocus` inside the panel **and** the 2px ember border on the same frame).
  //
  for (int i = 0; i < maxTabs; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final Iterable<FocusNode> nodes = tester
        .widgetList<Focus>(
          find.descendant(of: finder, matching: find.byType(Focus)),
        )
        .map((Focus focus) => focus.focusNode)
        .whereType<FocusNode>();
    if (nodes.isNotEmpty && nodes.first.hasFocus) return;
    if (_primaryFocusIsInside(tester, finder)) return;
  }
  throw StateError(
    'tabUntilFocused: nothing under $finder took focus after $maxTabs tabs',
  );
}

bool _primaryFocusIsInside(WidgetTester tester, Finder finder) {
  final FocusNode? node = FocusManager.instance.primaryFocus;
  if (node == null || !node.hasFocus) return false;

  // ## PATH 1 — A NODE THE `Focus` WIDGET WAS **GIVEN**
  //
  // `Focus(focusNode: …)` publishes the node as a widget field, so every node a finder
  // contains can be read straight off the tree. "Is the primary focus one of the nodes
  // the finder contains" is the whole claim, and `FocusNode` defines no `==` so
  // `contains` compares by identity anyway.
  //
  // **`contains` and not `identical`,** which is a readability choice as much as a gate
  // one: spelling this as an `identical(` site would put a shared-harness line into
  // `no_identical_on_converted_types_test.dart`'s audited table — a row about a widget
  // focus helper, in a gate about `freezed` — and that table's own rule is that every
  // row must describe a converted type.
  final List<FocusNode> declared = tester
      .widgetList<Focus>(
        find.descendant(of: finder, matching: find.byType(Focus)),
      )
      .map((Focus focus) => focus.focusNode)
      .whereType<FocusNode>()
      .toList();
  if (declared.contains(node)) return true;

  // ## PATH 2 — A NODE A `Focus` **OWNS**, WHICH PATH 1 CANNOT SEE
  //
  // `Focus` without a `focusNode` creates one in its `State`, so the **widget's field is
  // null** and there is nothing to read off the tree. This is not a corner case: it is
  // what `focus_ring_gate_test.dart`'s two negative controls (`_RinglessButton`,
  // `_WrongRingButton`, both `Focus(child: …)`) and anything else that wraps raw
  // `Focus` do. A helper that only had Path 1 would throw `StateError` on all of them,
  // which is why this was not found by reading the code — it was found by the suite.
  //
  // `FocusNode.context` is the way in: it is the `Focus` element's context, and walking
  // **element parents** is containment. `FocusNode.ancestors` would answer a different
  // question (which `FocusNode`s enclose this one) and cannot express "inside this
  // widget subtree" at all, because the enclosing widget need not own a node.
  final BuildContext? focusContext = node.context;
  if (focusContext == null) return false;
  final Set<Element> roots = finder
      .evaluate()
      .map((Element element) => element)
      .toSet();
  // `visitAncestorElements` rather than a `parent` getter: `Element` has no `parent`,
  // and this is the framework's own ancestor walk — the one `find.ancestor` uses. It
  // returns `void` on this SDK, so the hit is carried out of the visitor by a flag and
  // the visitor returns `false` to stop climbing the moment it is set.
  bool found = false;
  (focusContext as Element).visitAncestorElements((Element ancestor) {
    // **`true` CONTINUES the walk and `false` stops it** — the visitor's return value
    // is "keep going?", not "did you find it?". Returning `false` for "not this one"
    // stops after the first ancestor, which reads like a correct containment check and
    // silently answers `false` for everything. Measured: the first version of this line
    // made `focus_ring_gate_test.dart`'s two negative controls throw `StateError` from
    // `tabUntilFocused`, i.e. the failure looked like "the widget is not focusable".
    if (roots.contains(ancestor)) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

/// The `Border`s currently painted anywhere under [finder].
///
/// The focus-ring gate compares these against [evaFocusRingBorder], so it reads
/// what is **rendered** rather than re-deriving the number under test. A gate that
/// re-derives the value it is checking agrees with a wrong widget whenever both
/// are wrong the same way.
List<Border> renderedBorders(WidgetTester tester, Finder finder) {
  final List<Border> borders = <Border>[];
  for (final DecoratedBox box in tester.widgetList<DecoratedBox>(
    find.descendant(of: finder, matching: find.byType(DecoratedBox)),
  )) {
    final Decoration decoration = box.decoration;
    if (decoration is! BoxDecoration) continue;
    // `BoxDecoration.border` is a `BoxBorder`, because a decoration may also be
    // rounded on some sides only. §14's ring is a uniform `Border.all`, so a
    // partial border is simply not a ring and is skipped — which is why the gate
    // also asserts the count, not just the presence of a match.
    final BoxBorder? border = decoration.border;
    if (border is Border) borders.add(border);
  }
  return borders;
}

/// The [SemanticsNode] at [finder].
///
/// A helper rather than `tester.getSemantics(finder)` spelled out at every call
/// site for one reason: `SemanticsNode` lives in `package:flutter/semantics.dart`,
/// which `material.dart` does **not** re-export, so every file that asserts on a
/// node has to add an import that is otherwise unused. Here it is used once.
///
/// `finder` must resolve to exactly one node. [SemanticsNode] is not `Object`-safe
/// across subtree rebuilds, so it is read eagerly and not held.
SemanticsNode semanticsOf(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder);

/// Every [SemanticsData] in the semantics tree, root first.
///
/// ## WHY A WALK AND NOT `tester.getSemantics(find.byType(…))`
///
/// Because it answers a different question, and for half this design system the
/// wrong one. `getSemantics` returns the node **nearest the finder**, walking up
/// to the closest semantics boundary — and whether that boundary is the widget
/// depends on how the widget happens to be built:
///
/// - `IconActionButton` is wrapped in a `Tooltip`, so `find.byType` resolves to a
///   node above the button and reads `label=""`, `isButton == false`. The button's
///   own node is real and is reachable only by label.
/// - `ErrorView`'s own node is the `Semantics(liveRegion:)` around the column; the
///   control a reader activates is the `EvaButton` inside it.
/// - `SegmentedControl` contributes **four** nodes — the track and three segments
///   — and no single `getSemantics` call can see all of them.
/// - a leaf node whose subtree was dropped by `excludeSemantics: true` has
///   `rect == Rect.zero`, so rect-containment membership silently finds nothing
///   for a chip, `EvaToggle`, `IconActionButton` or `GlassSurface`.
///
/// A rect-containment walk was tried and rejected for exactly that last reason:
/// it returned zero nodes for four of the widgets it was supposed to attribute,
/// which would have made "this widget has no tap action" pass for the wrong
/// reason — §7's "a gate that cannot fail" wearing a different hat.
///
/// So the walk is over the **whole** tree, and attribution is done by the caller
/// on the `SemanticsData`: each widget is pumped alone, so a node carrying a
/// `SemanticsAction.tap` is that widget's unless the harness itself contributes
/// one. It does not: `evaPrimitiveHarness`'s scaffolding nodes are the route
/// node and the `[MediaQuery]`, and both come back with no actions at all.
///
/// Fails closed when semantics are off. `AutomatedTestWidgetsFlutterBinding`
/// turns the tree on for every `testWidgets`, so a null owner means the caller
/// disposed its handle too early — and an empty list over a disabled tree would
/// make every "no action" assertion vacuously true.
List<SemanticsData> semanticsTree(WidgetTester tester) {
  final List<SemanticsNode> roots = _semanticsRoots(tester);
  expect(
    roots,
    isNotEmpty,
    reason:
        'no pipeline owner in the tree has a semantics owner, so every assertion '
        'over the semantics tree would be vacuously true. Do not dispose the '
        'handle before the walk.',
  );
  final List<SemanticsData> found = <SemanticsData>[];
  void visit(SemanticsNode node) {
    found.add(node.getSemanticsData());
    node.visitChildren((SemanticsNode child) {
      visit(child);
      return true;
    });
  }

  for (final SemanticsNode root in roots) {
    visit(root);
  }
  return found;
}

/// Every semantics root reachable from the binding's **root** pipeline owner.
///
/// Recursive, because the root owner is not the owner: `RendererBinding`'s default
/// `createRootPipelineOwner()` returns a root that manages no render tree, and the
/// view's `ViewPipelineOwner` — which is the one holding the `SemanticsOwner` — is
/// its *child*. Checking only the root finds nothing, which is a gate that fails
/// for a reason that has nothing to do with the code under test.
///
/// This is the framework's own shape, not an invention: `finders.dart`'s
/// `_SemanticsFinder.allRoots` walks the same tree from
/// `TestWidgetsFlutterBinding.instance.rootPipelineOwner` for exactly this
/// reason. `PipelineOwner.pipelineOwner` is the deprecated one-shot getter and
/// `dart analyze --fatal-infos` rejects it.
List<SemanticsNode> _semanticsRoots(WidgetTester tester) {
  final List<SemanticsNode> roots = <SemanticsNode>[];
  void collect(PipelineOwner owner) {
    final SemanticsNode? root = owner.semanticsOwner?.rootSemanticsNode;
    if (root != null) roots.add(root);
    owner.visitChildren(collect);
  }

  collect(tester.binding.rootPipelineOwner);
  return roots;
}

/// The nodes in [semanticsTree] that offer [action].
///
/// The §14 gates' unit of currency. Every one of them is a question about what a
/// screen reader can *do*, which no flag and no `Semantics` widget can answer —
/// a control can carry `isButton` and a label and still have nothing to activate.
List<SemanticsData> nodesOffering(
  WidgetTester tester,
  SemanticsAction action,
) => <SemanticsData>[
  for (final SemanticsData data in semanticsTree(tester))
    if (data.hasAction(action)) data,
];

/// One interactive design-system widget, how to build it, and what a screen
/// reader must be able to do with it.
///
/// A named record rather than a bare `Type` because the two §14 gates need
/// different things from each entry and neither of them is discoverable:
///
/// - [focusRingGateTest] needs a widget it can Tab to and read a rendered
///   [Border] off;
/// - the activatable gate needs a [SemanticsAction] **and** the label of the node
///   a reader lands on, and `getSemantics(find.byType(…))` cannot supply the
///   second one for half this list (see [semanticsTree]).
typedef InteractiveWidget = ({
  Type widget,
  String name,
  Widget Function() build,
  SemanticsAction activation,
  String tappableLabel,
});

/// Every interactive widget in the design system.
///
/// **One list, two gates.** `focus_ring_gate_test.dart` proves each of these
/// paints §14's ring when focused; `controls_test.dart` proves each offers
/// [InteractiveWidget.activation] to a screen reader. They are the same §14 rows
/// over the same widgets, and while each list was private to its own file they
/// could drift — which is exactly what happened: the ring's gate gained a
/// behaviour while the activatable gate did not exist, and six of these eleven
/// shipped a semantics node a reader could read but not press.
///
/// **Named rather than discovered**, because discovering them means pumping every
/// widget through every constructor — some of which are illegal without arguments
/// the real call sites supply, and one of which (`EvaTextField`) owns a
/// `TextEditingController` its caller must dispose. What *is* mechanical is the
/// **source** gate in `focus_ring_gate_test.dart`: a widget that lands declaring a
/// callback and carrying no ring fails without an edit to this list. So adding a
/// row here is the deliberate act for the *behavioural* half, and skipping it is
/// what the reviewer's over-claim #2 was about.
///
/// [InteractiveWidget.tappableLabel] is the accessible name of the control a
/// reader activates. For a widget that composes others (`ErrorView`'s retry,
/// `FontSizeStepper`'s two steppers) it is the name of one of them, and it is
/// what stops "some node in the tree is tappable" from passing for a widget that
/// has quietly lost its own action.
final List<InteractiveWidget> kInteractiveWidgets = <InteractiveWidget>[
  (
    widget: EvaButton,
    name:
        'redesign.html:381 — the three button roles: .cta, .qnext (:363) and '
        '.ghosts button (:388)',
    build: () => const EvaButton(
      labelFamily: EvaTypography.uiFamily,
      label: 'Sign in',
      onPressed: _noop,
    ),
    activation: SemanticsAction.tap,
    tappableLabel: 'Sign in',
  ),
  (
    widget: EvaTextField,
    name:
        'redesign.html:376 — the `.field input`; the prototype\'s defect #8 made '
        'its own Input readOnly',
    // The `Material` is a `TextField` requirement, not decoration: its
    // `InputDecorator` asserts on one. A real screen gets it from `Scaffold`,
    // and this harness has no `Scaffold`.
    build: () => Material(
      type: MaterialType.transparency,
      child: EvaTextField(label: 'Email', controller: TextEditingController()),
    ),
    // A field is not "clicked" — activating it puts the caret in it, which is
    // `TextField`'s own `onTap` semantics and arrives on the field's node. So the
    // activation a reader performs is still `SemanticsAction.tap`; what it means
    // is different, and asserting the action rather than the meaning is what keeps
    // this one row in the same gate as the ten buttons.
    activation: SemanticsAction.tap,
    tappableLabel: 'Email',
  ),
  (
    widget: SegmentedControl<String>,
    name: 'SettingsScreen theme picker — Phase 3 keyboard gate',
    build: () => SegmentedControl<String>(
      values: const <String>['Light', 'Dark', 'System'],
      selected: 'Dark',
      labelOf: (String value) => value,
      onChanged: _noopString,
    ),
    // The track, not a segment: the track is the control's single tab stop and the
    // node that owns the focus ring, so it is the one a reader activates from
    // outside. Its three segments are separate, individually-labelled nodes.
    activation: SemanticsAction.tap,
    tappableLabel: 'Dark',
  ),
  (
    widget: EvaToggle,
    name: 'redesign.html:423 — the `.tgl` switch',
    build: () => const EvaToggle(
      value: true,
      onChanged: _noopBool,
      labels: toggleLabels,
    ),
    activation: SemanticsAction.tap,
    tappableLabel: 'On',
  ),
  (
    widget: FontSizeStepper,
    name: 'redesign.html:693 — the "Type size" range row',
    build: () => const FontSizeStepper(
      step: 3,
      onChanged: _noopInt,
      labels: FontSizeStepperLabels(
        decrease: 'Decrease font size',
        increase: 'Increase font size',
        track: 'Font size',
      ),
    ),
    // The steppers, not the track: the track is a `GestureDetector` deliberately
    // left out of the focus order (see `_delegatesFocusRingTo`), so the two
    // `IconActionButton`s are the surfaces a reader can actually press.
    activation: SemanticsAction.tap,
    tappableLabel: 'Decrease font size',
  ),
  (
    widget: IconActionButton,
    name: '§14 "icon-only buttons have no accessible name"',
    build: () => const IconActionButton(
      tooltipFamily: EvaTypography.uiFamily,

      icon: Icons.arrow_back,
      tooltip: 'Back',
      onPressed: _noop,
    ),
    activation: SemanticsAction.tap,
    tappableLabel: 'Back',
  ),
  (
    widget: TextLink,
    name:
        "the superseded prototype's 'Create account' link — the redesign has no "
        'counterpart',
    build: () => const TextLink(label: 'Create account', onPressed: _noop),
    activation: SemanticsAction.tap,
    tappableLabel: 'Create account',
  ),
  (
    widget: SettingsTile,
    name: 'redesign.html:419 — the `.srow`, when the row itself is tappable',
    build: () => const SettingsTile(
      title: 'Edit profile',
      trailing: SizedBox(width: 16, height: 16),
      onTap: _noop,
    ),
    activation: SemanticsAction.tap,
    tappableLabel: 'Edit profile',
  ),
  (
    widget: ErrorView,
    name: 'Phase 5 error mapper — the prototype has neither state view',
    build: () => const ErrorView(
      message: 'Could not load today\'s reading.',
      onRetry: _noop,
      retryLabel: 'Retry',
      retryFamily: EvaTypography.uiFamily,
    ),
    // The retry button. `ErrorView`'s own node is a `Semantics(liveRegion:)` and
    // has no action by design — it announces the failure, the button acts on it.
    activation: SemanticsAction.tap,
    tappableLabel: 'Retry',
  ),
  (
    // Phase 2's widget, and the reason this gate is not "the Tier-1 widgets".
    // `GlassSurface(onTap:)` is interactive and shipped without a focus node at
    // all, so Tab could not reach it.
    widget: GlassSurface,
    name:
        'Phase 2 — the superseded prototype had eight glass surfaces, two of them '
        'tappable',
    build: () => const GlassSurface(
      onTap: _noop,
      semanticLabel: "Today's reading",
      padding: EdgeInsets.all(EvaSpacing.sm),
      child: SizedBox(width: 200, height: 60),
    ),
    activation: SemanticsAction.tap,
    tappableLabel: "Today's reading",
  ),
  (
    // Task 5.7's slider. **THE ACTIVATION IS `increase`, NOT `tap`** — a slider is
    // not a button, and §14's row for it is "a control the reader can operate",
    // not "a control the reader can press". `Semantics(increase: …)` and
    // `Semantics(decrease: …)` are what `Semantics(slider: true)` carries, and
    // asserting `tap` here would have passed on a node that a reader could
    // neither increase nor decrease.
    widget: EvaRangeSlider,
    name: 'Task 5.7 — the Workshop\'s range input (redesign.html:429-430)',
    build: () => const EvaRangeSlider(
      value: 42,
      min: 18,
      max: 110,
      onChanged: _noopInt,
      semanticLabel: 'Reach',
      valueLabel: '42',
    ),
    activation: SemanticsAction.increase,
    tappableLabel: 'Reach',
  ),
];

/// The controls that §14's disabled row applies to, and how to build each one
/// disabled.
///
/// A **separate** list from [kInteractiveWidgets] on purpose. Folding "and here is
/// it switched off" into the same records would make the enabled gate and the
/// disabled gate assert over the same eleven cases, which is not what either is
/// about: the first asks whether a live control is pressable, the second asks
/// whether an inert one is **genuinely** unreachable — that its action is absent,
/// not present-and-flagged. A reader who activates a control announced as
/// "disabled" and gets a response has been told a lie, and only a node with the
/// action *removed* can satisfy both halves.
final List<InteractiveWidget> kDisabledWidgets = <InteractiveWidget>[
  (
    widget: EvaButton,
    name:
        "the prototype's `opacity: disabled ? 0.45` — the redesign has no "
        'counterpart',
    build: () =>
        const EvaButton(labelFamily: EvaTypography.uiFamily, label: 'Sign in'),
    activation: SemanticsAction.tap,
    tappableLabel: 'Sign in',
  ),
  (
    widget: TextLink,
    name: 'the same `onPressed == null` rule, in the link',
    build: () => const TextLink(label: 'Create account'),
    activation: SemanticsAction.tap,
    tappableLabel: 'Create account',
  ),
  (
    widget: IconActionButton,
    name: '§14:39 — a disabled icon button is invisible to Tab',
    build: () => const IconActionButton(
      tooltipFamily: EvaTypography.uiFamily,
      icon: Icons.arrow_back,
      tooltip: 'Back',
    ),
    activation: SemanticsAction.tap,
    tappableLabel: 'Back',
  ),
  (
    widget: SettingsTile,
    name: 'redesign.html:650 — the row is inert; the control in it is tappable',
    build: () => const SettingsTile(
      title: 'Notifications',
      trailing: SizedBox(width: 44, height: 24),
    ),
    activation: SemanticsAction.tap,
    tappableLabel: 'Notifications',
  ),
  (
    widget: GlassSurface,
    name: 'a panel with no onTap adds no node of its own at all',
    build: () => const GlassSurface(child: SizedBox(width: 200, height: 60)),
    activation: SemanticsAction.tap,
    tappableLabel: "Today's reading",
  ),
];

void _noop() {}
void _noopBool(bool value) {}
void _noopInt(int value) {}
void _noopString(String value) {}

/// The two position names the design system's switch is pumped with.
///
/// **A fixture, not production copy.** `EvaToggle`'s `labels` became required in
/// Phase 9 because the widget had been publishing `Semantics(label: value ? 'On' :
/// 'Off')` — two English words on the Arabic arm — and a default would have let the
/// next design-system widget reintroduce them. This constant is the *test* spelling
/// of those two words; the shipped spelling is `AppLocalizations`'s
/// `settingsMotionOn` / `settingsMotionOff`, and
/// `test/features/settings/presentation/pages/settings_page_test.dart` asserts the
/// Arabic arm renders the Arabic ones rather than these.
const EvaToggleLabels toggleLabels = EvaToggleLabels(on: 'On', off: 'Off');
