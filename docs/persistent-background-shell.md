# Persistent background shell — hoisting the ambient above the router

**Status:** implementation plan. **Not an authority document.** Where this file
disagrees with [`docs/agents/AGENT_CONTEXT.md`](agents/AGENT_CONTEXT.md), the
authority document wins.

**Scope discipline, and it is unusual for this repository:** this plan writes
**production code only**. It adds no tests, no harnesses, no `tool/` scripts, no
`pubspec` entries, no generated code, and no other documentation. The one file
outside `lib/` that this plan produces is this file. The consequence — four
existing checks observe this change and one of them will go stale — is stated in
[Trade-offs](#11-trade-offs) rather than hidden.

---

## 1. The pattern

**Persistent backdrop.** A single background layer is mounted once, above the
`Navigator`, and every page is transparent over it. Navigation therefore changes
the content layer only; the background is not a child of any route, so no route
transition can translate, scale, or fade it.

Other names for the same shape: fixed background, root-level ambient layer,
skybox (game engines), content-only transition (motion design). The CSS analogue
is `background-attachment: fixed`.

### 1.1 The prototype already has this shape

`eva/redesign.html:498` is one `<canvas id="amb">`, a **sibling** of the seven
`<section class="route">` elements that begin at `:503`. The route transition at
`:128` — `.route{transition:transform .4s var(--e-light),opacity .4s …}` —
applies to the sections, not to the canvas. The aurora never moves.

### 1.2 This client diverges

`NeuralScaffold` mounts `LumenBackground(tier: tier)` as the first child of the
screen's `Stack` (`lib/core/design_system/widgets/neural_scaffold.dart:366`), so
the aurora is a child of the route and inherits the route transition.

Two consequences, both structural rather than aesthetic:

1. **Both routes paint during a push or pop.** `TransitionRoute` clears the
   overlay entry's `opaque` flag for the duration of the animation
   (`packages/flutter/lib/src/widgets/routes.dart:293-308`: `forward`/`reverse`
   set `overlayEntries.first.opaque = false`; only `completed` restores it). So
   two `LumenBackground`s — two `LumenCanvas` painters, two `FragmentShader`
   instances, two uniform buffers, two full-screen textures — are rasterised
   during every navigation.
2. **The aurora slides, scales, and fades with the page.** `EvaMotion.goneSlide`
   wraps the page in `Opacity` + `Transform.translate` + `Transform.scale`
   (`lib/core/design_system/tokens/eva_motion.dart:849-854`), and the incoming
   and outgoing copies are at different offsets and scales mid-transition. Two
   half-alpha auroras at different transforms over the flat canvas is a moving
   seam, not a cross-fade.

### 1.3 What this plan does not touch

Deliberately out of scope, each for its own reason:

| not changed | why |
| --- | --- |
| `lib/app/router/app_router.dart` | the transition is not the defect; what the transition wraps is |
| `lib/core/design_system/tokens/eva_motion.dart` | `goneSlide` and `tabSwap` keep their numbers and their curves |
| `lib/core/design_system/effects/lumen_background.dart` | the aurora widget is unchanged; only its **mount point** moves |
| `shaders/lumen.frag` | untouched, as the reader required (`docs/PERFORMANCE.md` §3.3) |
| `lib/app/router/dock_shell_page.dart` | the dock is already a shell sibling; the tabs become transparent through `NeuralScaffold` |
| `WitnessSky` | `/reading` only; it is content, not an app-wide layer |
| `bottomFade` scrim | opt-in per screen (`bottomFade: false` on most), so hoisting it would paint a scrim where none is wanted |
| `lib/core/design_system/effects/lumen_scene.dart` | the scene is already app-global; no change is needed for one canvas |

---

## 2. Preconditions (human decision, before any agent starts)

The working tree is on `perf/structural-performance-gates` with **453 unstaged
changes**, including the deletion of the entire `test/` tree (386 files) and
`eva/`. That is not this plan's doing and must not be "fixed" by an agent.

| decision | effect on this plan |
| --- | --- |
| deletions are **unintended** → `git checkout -- test eva` | gates 4, 6 and 7 become available |
| deletions are **intended** | gates 4, 6 and 7 cannot run; `citation_check.py` cannot resolve `eva/`; `flutter test` cannot load a single file |

**An agent must not run that `git checkout` on its own initiative.** It restores
126,122 deleted lines across 386 files, and the deletions may be deliberate.

The plan is executable either way. What changes is how much of §9 can be
honestly reported.

---

## 3. Target tree

```text
MaterialApp.router
└── builder: LumenBackdrop                    ← new, above the Navigator
    ├── LumenBackdropScope                    ← presence flag for pages
    │   └── Stack(fit: expand)
    │       ├── ColoredBox(canvas)            ← the fill the Scaffold used to paint
    │       ├── LumenBackground()             ← ONE for the app's lifetime
    │       └── Router / Navigator
    │           ├── DockShellPage
    │           │   └── AutoTabsRouter → IndexedStack
    │           │       ├── HomePage      → NeuralScaffold (transparent, no ambient)
    │           │       ├── CommunionPage → NeuralScaffold (transparent, no ambient)
    │           │       └── JourneyPage   → NeuralScaffold (transparent, no ambient)
    │           └── ReadingPage / QuizPage / SettingsPage / … (transparent)
    └── (Overlay entries — dialogs, sheets — composite above the pages)
```

A **standalone** `NeuralScaffold` — a widget test, a preview, a harness that
pumps a page directly — has no scope above it and keeps its local
`LumenBackground` and its opaque `Scaffold`. That is what keeps every existing
page-level test unchanged.

---

## 4. The surgical change list

Four files. One is new. The other three are edited in place. No other file in
the repository changes.

> **Line numbers in this section are against the working tree at the time of
> writing, not `HEAD`.** All four files carry uncommitted changes —
> `git diff --stat` over them reads **202 insertions, 632 deletions** — and
> `lumen_background.dart` is **131** lines here against **255** in `HEAD`. A
> line number read from `HEAD` will not land, so an implementing agent must
> locate each hunk by its code, not by its number. The hunks below are quoted
> exactly so that the code is the locator.

### 4.1 New — `lib/core/design_system/effects/lumen_backdrop.dart`

```dart
import 'package:evangelion/core/design_system/effects/lumen_background.dart';
import 'package:evangelion/core/design_system/tokens/eva_colors.dart';
import 'package:flutter/widgets.dart';

/// The app's **one** ambient layer, mounted above the router.
///
/// ## WHY THIS EXISTS
///
/// The prototype mounts a single `<canvas id="amb">` as a **sibling** of its
/// route sections (`eva/redesign.html:498`, routes from `:503`), and its route
/// transition transforms and fades `.route` alone (`:128`). The aurora
/// therefore never moves, scales, or fades when the reader navigates.
///
/// This client had one [LumenBackground] **per screen** — `NeuralScaffold`
/// mounts it as the first child of the screen's `Stack` — so the aurora was a
/// child of the route and inherited the route transition. Two consequences:
///
/// * during a push or pop **both routes paint**: `TransitionRoute` clears the
///   overlay entry's `opaque` flag for the duration of the animation
///   (`packages/flutter/lib/src/widgets/routes.dart:293-308`), so the same
///   full-screen shader was rasterised twice per painted frame;
/// * the aurora slid, scaled, and faded with the page, which is a visible
///   divergence from the prototype.
///
/// Mounting it here — in `MaterialApp.builder`, above the `Navigator` — makes
/// it a sibling of the routes in this client too. Pages become transparent
/// through [LumenBackdropScope], and the transition animates only what the
/// reader is actually navigating between.
///
/// ## WHAT IT PAINTS, AND WHY THE CANVAS IS HERE
///
/// The stack is the prototype's `.screen` (`:45` — `background: var(--void-1)`,
/// `position: relative`): the canvas fill, then the ambient, then the app.
/// [LumenBackground] paints the canvas **only in its fallback arm**
/// (`lumen_background.dart:88-90`), so the fill under the shader has to live
/// here — it used to be the `Scaffold`'s `backgroundColor`
/// (`neural_scaffold.dart:313`). The ambient's own inset is `:46`
/// (`.screen canvas{position:absolute;inset:0}`), which is why the `Stack` is
/// `StackFit.expand`.
///
/// The `ColoredBox` is also what keeps the fallback honest: a reader who turns
/// the shader off in the Workshop gets a flat canvas, exactly as before.
class LumenBackdrop extends StatelessWidget {
  /// Wraps [child] in the app's canvas and ambient.
  const LumenBackdrop({required this.child, super.key});

  /// The app — normally the router.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LumenBackdropScope(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // `eva/redesign.html:45` — `.screen{…background:var(--void-1)}`, the
          // screen root's fill, which the `Scaffold` used to paint.
          ColoredBox(color: context.colors.canvas),
          // **`const` is load-bearing.** `Element.updateChild` short-circuits
          // when the new widget is identical to the old one, and a const
          // widget is canonical — so a rebuild of this widget (a font-step
          // change, a theme change) stops here instead of rebuilding the
          // ambient's `CustomPaint` and `RepaintBoundary` widgets.
          const LumenBackground(),
          child,
        ],
      ),
    );
  }
}

/// Announces that a [LumenBackdrop] is above this subtree.
///
/// **A presence flag, not a value.** The backdrop has nothing to pass down:
/// the tier is resolved from `MediaQuery` by [LumenBackground], the scene and
/// the preferences are already app-global (`NeuralMotionScope`,
/// `LumenPreferencesScope`, both above `MaterialApp`), and the canvas colour
/// comes from the theme. So the only question a page asks is "is there one
/// above me?", and the answer cannot change while the app is running.
///
/// Read with [isPresent], which uses `getInheritedWidgetOfExactType` — a
/// **non-dependent** lookup. A dependent lookup would register every page as a
/// dependent of a widget that never notifies, which is a subscription with no
/// publisher.
class LumenBackdropScope extends InheritedWidget {
  /// Marks [child] as living under a [LumenBackdrop].
  const LumenBackdropScope({required super.child, super.key});

  /// Whether a [LumenBackdrop] is above [context].
  ///
  /// `false` for a standalone page — a widget test, a preview, a harness —
  /// which is why `NeuralScaffold` keeps its local ambient in that case.
  static bool isPresent(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LumenBackdropScope>() != null;

  @override
  bool updateShouldNotify(LumenBackdropScope oldWidget) => false;
}
```

**Why these imports and not the barrel:** `lumen_background.dart` imports its
siblings directly rather than through the barrel, and the barrel exports this
file — so a barrel import here would be self-referential. Follow the file that
already does it right.

**Why `LumenBackdropScope` is an `InheritedWidget` and not a `bool` parameter on
`NeuralScaffold`:** a parameter would have to be threaded through every page —
**thirteen** `NeuralScaffold` call sites today — and every harness, and a page
could then disagree with the app. A scope is one fact in one place. The
orphan-widget gate also treats an `InheritedWidget` as **not a widget**, so this
adds no inventory entry (`tool/gates/orphan_widget_check.py`, "what counts as a
widget").

### 4.2 Edit — `lib/core/design_system/barrel.dart`

One line, in the alphabetical `effects/` block, **before**
`lumen_background.dart` (`backd` < `backg`):

```dart
export 'package:evangelion/core/design_system/effects/ambient_tick_budget.dart';
export 'package:evangelion/core/design_system/effects/gold_flecks.dart';
export 'package:evangelion/core/design_system/effects/lumen_backdrop.dart';   // ← new
export 'package:evangelion/core/design_system/effects/lumen_background.dart';
```

The barrel test requires exactly one export per file under
`lib/core/design_system/`; the position matters because the test reads the
exports in source order.

### 4.3 Edit — `lib/app/app.dart:134-137`

**Before**

```dart
              builder: (BuildContext context, Widget? child) => EvaTypeScale(
                step: settings.fontStep,
                child: child ?? const SizedBox.shrink(),
              ),
```

**After**

```dart
              // **The backdrop is above the router, not inside a page.** One
              // ambient for the app's lifetime, so a route transition animates
              // the content and never the aurora — the prototype's own shape
              // (`eva/redesign.html:498`).
              builder: (BuildContext context, Widget? child) => LumenBackdrop(
                child: EvaTypeScale(
                  step: settings.fontStep,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
```

No import changes: `app.dart` already imports
`package:evangelion/core/design_system/barrel.dart` at line 8.

**Why the backdrop is outside `EvaTypeScale`:** the backdrop's own children are
a `ColoredBox`, a shader, and the app; none of them consumes a text scale. Being
outermost lets the `Stack` be the thing that fills the view.

### 4.4 Edit — `lib/core/design_system/widgets/neural_scaffold.dart`

Five hunks. Nothing else in the file changes.

**Hunk A — the class doc, line 57.** Append the split to the one-line summary:

```dart
/// The screen root: canvas, ambient background, safe area, status-bar inversion.
///
/// **The ambient is the app's when a [LumenBackdrop] is above the router** —
/// see [LumenBackdropScope]. A standalone scaffold keeps a local one, so a
/// widget test or a preview still renders a complete screen.
```

**Hunk B — the `tier` doc, lines 290-293.** State the new invariant:

```dart
  /// Forces a [LumenShaderTier] instead of resolving one. `null` resolves from
  /// the viewport and the reader's reduced-motion preference — see
  /// [LumenTiers].
  ///
  /// **Must be `null` under a [LumenBackdropScope]**, because the app's single
  /// ambient is the only one that may resolve a tier. `build` asserts it rather
  /// than ignoring it, so a screen that wants its own cannot ask silently.
  final LumenShaderTier? tier;
```

**Hunk C — the top of `build`, lines 296-302.** Add the lookup and the guard:

```dart
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    // The app mounts one ambient above the router (`app.dart`'s
    // `MaterialApp.builder`), so a screen under it contributes no background of
    // its own: a transparent `Scaffold` and no local `LumenBackground`.
    //
    // A standalone scaffold — a widget test, a preview — has no scope above it
    // and keeps both, which is what keeps every page harness unchanged.
    final bool hasBackdrop = LumenBackdropScope.isPresent(context);
    assert(
      !hasBackdrop || tier == null,
      'A NeuralScaffold under a LumenBackdrop may not pass tier:. The app owns '
      'the ambient; mount a local LumenBackground outside the backdrop scope.',
    );
```

**Hunk D — `backgroundColor`, line 313.**

```dart
      backgroundColor: hasBackdrop ? Colors.transparent : colors.canvas,
```

**Hunk E — the ambient child and its comment, lines 355-366.** Replace the
comment and make the mount conditional:

```dart
              // The ambient, **when this scaffold owns it**. Behind everything
              // and full-bleed: the prototype's background container is
              // `position: absolute; inset: 0` (`eva/redesign.html:46`), and
              // the screens above it rely on that to be immersive. The
              // [SafeArea] is applied to the *content*, not to the stack, so
              // the canvas reaches under the status bar.
              //
              // Under a [LumenBackdropScope] the ambient is the app's, mounted
              // once above the router — the prototype's own shape, where one
              // `<canvas id="amb">` is a **sibling** of the route sections
              // (`eva/redesign.html:498`) and the transition at `:128`
              // therefore animates the content and never the aurora.
              if (!hasBackdrop) LumenBackground(tier: tier),
```

**Why the `Scaffold` stays.** It is made transparent, not removed. Removing it
would take `Material`, `InkWell` splashes, `SystemUiOverlayStyle`, `SafeArea`
handling, and the `bottomFade` scrim with it — a much larger diff for no
benefit. A transparent `Material` with elevation `0` paints nothing; the
`Scaffold`'s other semantics are unchanged.

**Why an assert rather than silently ignoring `tier:`.** No page passes `tier:`
today, so the assert cannot fire in the current tree. It exists so that the
first page that tries gets a loud failure instead of a second full-screen
ambient layered over the first — the exact class of defect that a silent
"ignored" parameter produces.

---

## 5. Design rules the implementation must hold

### 5.1 Testability

- **The standalone arm is preserved.** `LumenBackdropScope.isPresent` is `false`
  when there is no scope, so every existing page test, golden, and preview keeps
  its own ambient and its opaque `Scaffold`. No harness needs a new wrapper.
- **The scope is mountable in isolation.** It is a plain `const`
  `InheritedWidget` with a `child`; a test or a preview can mount
  `LumenBackdrop(child: …)` under a `Directionality` (or a `MaterialApp`) with
  no router, no DI, and no session.
- **No new seam is introduced.** The change adds no injectable dependency, no
  clock, and no global. The only new fact is a boolean in the widget tree.
- **`LumenBackdrop` is a `StatelessWidget` with one required child.** There is
  no hidden state to reset between pumps.

### 5.2 Scalability

- **The scope is the single switch.** A second surface that needs a different
  ambient (a modal preview, a print layout) simply mounts its own
  `LumenBackground` outside the scope. It does not need a new parameter, a new
  enum, or a change to `NeuralScaffold`.
- **The tier stays a device fact.** It is resolved from `MediaQuery` by
  `LumenBackground`; the backdrop does not accept an override. If a future
  requirement needs one, the honest place is a `tier` on `LumenBackdrop`, and
  the scope can carry it — not a per-page parameter.
- **No route knowledge in `effects/`.** `lumen_backdrop.dart` must not import
  `auto_route`, `app/`, or any feature. It composes a background and a child;
  that is the whole contract.

### 5.3 Maintainability

- **One ambient, one mount point, one file.** A reader looking for "where does
  the aurora live?" is answered by `app.dart` and one grep for `LumenBackdrop`.
- **Names are documented where they collide.** `LumenBackground` is the aurora;
  `LumenBackdrop` is the layer that hosts it once for the app. Both class docs
  say so.
- **The invariant is executable.** The assert in `build` is the rule, not a
  comment.
- **No `// ignore:`.** The repository forbids it in hand-written code, and this
  change needs none.
- **Explicit types everywhere.** `final EvaColors colors`, `final bool
  hasBackdrop` — the analyzer runs with `strict-casts`, `strict-inference`,
  `strict-raw-types`, `always_declare_return_types`, and
  `prefer_final_locals`.

---

## 6. Sub-agent execution plan

The split is chosen by **file ownership and dependency**, not by convenience.
Two agents never edit the same file, and no agent runs `build_runner` or
`gen-l10n` (neither is needed: no annotations and no new strings).

| phase | agent | mode | owns | depends on | skill | exit criterion |
| --- | --- | --- | --- | --- | --- | --- |
| **P0** | *human* | — | working-tree decision (§2) | — | — | `git status` contains no unintended deletion |
| **P1** | `explore` (quick) | **parallel with P2** | read-only census | — | — | confirms: one `LumenBackground(` mount site, zero `tier:` callers, zero raw `Scaffold` pages, `app.dart` is the app root |
| **P2** | `general` | sequential | `effects/lumen_backdrop.dart` | P0 | `dart-flutter-patterns`, `dart-write-documentation` | file analyzes clean in isolation |
| **P3** | `general` | sequential | `barrel.dart` | P2 | `dart-run-static-analysis` | the export resolves; `LumenBackdropScope` is in scope in `app.dart` and `neural_scaffold.dart` |
| **P4a** | `general` | **parallel with P4b** | `app.dart` | P3 | `dart-flutter-patterns` | builder wraps the router child |
| **P4b** | `general` | **parallel with P4a** | `neural_scaffold.dart` | P3 | `dart-flutter-patterns` | transparent arm + fallback arm + assert |
| **P5** | `build-error-resolver` | sequential, **only if needed** | analyzer fixes | P4 | `dart-run-static-analysis` | `dart analyze --fatal-infos --fatal-warnings` reports zero issues |
| **P6** | `code-reviewer` | sequential | review | P5 | `flutter-dart-code-review` | no blocking findings against §5 |
| **P7** | main agent + Dart MCP | sequential | gates + runtime | P6 | `verification-before-completion` | §9's commands pass; hot restart clean |
| **P8** | main agent | optional | profile numbers | P7 | `benchmark` | before/after `rasterDuration` for transition frames |

**Why P1 runs parallel with P2.** P1 only reads. It re-establishes the census on
the tree the agent actually has, rather than trusting this document — the
repository's own lesson is that a gate over a surface nobody re-examined is a
gate that cannot fail.

**Why P2 and P3 are sequential.** The barrel export names a file that must
exist, and an export of a missing URI is an analyzer error. They are two edits
in two files, but they are one dependency.

**Why P4a and P4b are parallel.** Different files, and both depend only on P3's
export. Neither reads the other. If the parallel lane is unavailable, P4b first
is the safer order: it is the file with the invariant, and it is the one that
would reveal a design problem.

**Why P5 is conditional.** The change is small enough that the main agent can
run `dart analyze` itself. `build-error-resolver` is for a red tree, not a
ceremony.

**Why P6 and P7 are sequential.** The reviewer must see the tree the gates ran
on. A review of a different tree is a review of a different change.

### 6.1 Handoff contract (paste into every implementation sub-agent prompt)

```text
Scope: production code only.
- Edit exactly the file and hunk named below. Do not reformat the file.
- Do NOT create or edit anything under test/, tool/, docs/, .github/,
  pubspec.yaml, pubspec.lock, or any generated file.
- Do NOT run build_runner, gen-l10n, dart fix --apply, or git checkout.
- Do NOT add a dependency, a lint suppression, or a // ignore: directive.
- If the hunk does not apply cleanly, STOP and report. Do not invent a
  different design.
- Report: the diff, `dart analyze <file>` output, and anything surprising.
```

---

## 7. Skills

Required for this change:

| skill | phase | why it is the right one |
| --- | --- | --- |
| `dispatching-parallel-agents` | orchestration | decides the P1∥P2 and P4a∥P4b splits and keeps two writers off one file |
| `dart-flutter-patterns` | P2, P4 | widget composition, `InheritedWidget` semantics, `const` canonicalisation, `StatelessWidget` shape |
| `dart-write-documentation` | P2, P4 | the repository's doc-comment density is part of the code, not decoration; every new public symbol carries its reason and its citation |
| `dart-run-static-analysis` | P3, P5 | `dart analyze --fatal-infos --fatal-warnings` and `dart fix --dry-run` are the objective gate |
| `flutter-dart-code-review` | P6 | the library-agnostic Flutter review checklist: widget best practice, state management, performance, accessibility |
| `verification-before-completion` | P7 | evidence before the "done" claim; the repository's §7 gates are commands, not adjectives |
| `benchmark` | P8 (optional) | its **Mode 4 before/after** protocol, adapted to the repository's `PERF_TRACE` instrument; its web metrics (LCP/CLS/INP) do not apply |

Explicitly **not** used:

| skill | why not |
| --- | --- |
| `tdd` / `test-driven-development` / `tdd-guide` | this task's scope excludes tests. The repository's §6 red-first protocol is deliberately overridden here, and §10 records the cost |
| `systematic-debugging` | contingency only: use it if the visual check in §9 regresses, not before |
| `using-git-worktrees` | the change is four files on an existing branch; a worktree adds a merge step with no isolation benefit |
| `security-review` | no input, auth, secret, or endpoint surface changes |

Optional, if the interface needs a second opinion before P2:
`codebase-design` — the question it answers is "is a two-symbol surface (one
widget, one presence scope) the right depth, or is it a pass-through?" It is
not required; the answer is already argued in §4.1.

---

## 8. Dart MCP tools

The Dart MCP server is the runtime half of the verification. In this
environment the catalog exposes four tools; **`hot_reload` is not one of them**,
so the post-change step is a **hot restart**.

| tool | phase | use |
| --- | --- | --- |
| `roots` | P0 | confirm the project root (`/home/fady/Projects/evangelion`) is registered; without it `read_package_uris` cannot resolve anything |
| `read_package_uris` | P1, P6 | read `package:auto_route` and Flutter package sources to confirm `AutoTabsRouter`'s `IndexedStack` and the transition semantics without shelling out |
| `hot_restart` | P7 | apply the change to the running app after the analyzer is green. A hot **restart**, not a reload: the widget tree above `MaterialApp` changes shape, and the state that matters (the scene, the preferences) is above it |
| `get_runtime_errors` | P7 | after the navigation script in §9.3, confirm no shader, layout, or `setState` exception was recorded |

If the app is not connected, start it first:

```bash
GSETTINGS_SCHEMA_DIR=/usr/share/glib-2.0/schemas flutter run -d linux
```

`get_runtime_errors` is also the tool that catches the one failure the analyzer
cannot: a `Stack` or `InheritedWidget` misuse that only asserts at build time.

---

## 9. Verification

### 9.1 Commands that must pass

```bash
dart format --output=none --set-exit-if-changed lib
dart analyze --fatal-infos --fatal-warnings
tool/verify_purity.sh
python3 tool/gates/orphan_widget_check.py
dart fix --dry-run          # the OUTPUT is the check; it exits 0 with work to do
tool/verify_linux_build.sh  # opt-in: wipes build/linux/x64/{debug,release}
```

| gate | what it proves for this change |
| --- | --- |
| format | the four files are `dart format`-clean |
| analyze | no type error, lint, or deprecated API; the assert and the conditional child compile |
| purity | `effects/lumen_backdrop.dart` did not reach Flutter from a pure-Dart directory, and no feature imported another feature |
| citations | `eva/redesign.html:498` and `:128`, added to `lib/` comments, resolve |
| orphan widgets | `LumenBackdrop` is reachable from the app root (`app.dart` constructs it); `LumenBackdropScope` is an `InheritedWidget` and is correctly invisible to the gate |
| fixable APIs | nothing new is fixable |
| Linux build | the app still builds after a `MaterialApp.builder` change |

### 9.2 Commands that cannot run until §2 is resolved

```bash
flutter test
flutter test --coverage
tool/verify_all.sh
```

If `test/` is still deleted, `tool/verify_all.sh` reports **`FATAL`** for gates
4, 6 and 7. `FATAL` (exit `2`) means **nothing was checked**, and it must not be
reported as a pass. `flutter test` with no `test/` directory is not "zero
failures"; it is no measurement at all.

### 9.3 The manual script (the part no gate can see)

Run `flutter run -d linux`, then, in order:

1. Sign in and land on `/`. The aurora is behind the dock.
2. Push `/reading`. **The aurora must not translate, scale, or fade.** Only the
   content moves. This is the whole change.
3. Idle four seconds on `/reading` — the aurora dims (the global `dimFocus`
   count). Pop — the dim releases. If the app stays dimmed, the release in
   `ReadingPage.dispose` did not run and the pop path is wrong.
4. Push and pop `/quiz`, `/settings`, `/servant/report`,
   `/servant/schedule`, `/servant/question`. Same result.
5. Switch dock tabs home → communion → journey → home. **The aurora must not
   blink.** Today `tabSwap` starts at `Opacity(0)`
   (`eva_motion.dart:988-989`), so it does.
6. Open the quiz result modal. It composites **above** the aurora, as the
   prototype's modals do.
7. Resize the window. The aurora resizes with it — it reads `MediaQuery` at the
   root.
8. Toggle light/dark in Settings. The light arm goes through `ColorFiltered`
   (`lumen_background.dart:102-109`); the dark arm does not.
9. Turn **Shaders** off in the Workshop. The flat canvas must still fill the
   window — this is the case the backdrop's own `ColoredBox` exists for. If the
   window goes black, the fill is missing.
10. `get_runtime_errors` — expect an empty list.

### 9.4 Optional measurement (no code written)

The repository already ships the instrument behind a compile-time flag, so this
needs no new file:

```bash
flutter run -d linux --profile --dart-define=PERF_TRACE=true
```

(`tool/perf/README.md:85`; the runbook's §"same machine, same flags, same mode"
applies — `--profile` against `--profile`.)

Drive the same script in both trees and compare **`rasterDuration` p50/p95 for
frames inside the 400 ms transition window** against frames outside it. A
session-wide average dilutes a twelve-frame event into noise, which is the one
way to make this change look like it did nothing.

---

## 10. Expected wins

Each row names what kind of number it is. **Measured** means a command produced
it; **computed** means arithmetic over the repository's recorded rates;
**structural** means a count or a line of source.

| win | evidence | kind |
| --- | --- | --- |
| One ambient during a route transition instead of two | `routes.dart:293-308` clears `opaque` for `forward`/`reverse`; the second mount is `neural_scaffold.dart:366` | structural |
| One `LumenCanvas`, one `FragmentShader`, one uniform buffer, one full-screen texture, one `RepaintBoundary` for the app's lifetime | `lumen_background.dart:92-95` and `:110`; `lumen_program.dart` already memoises the **program**, so this is the instance and the painter, not the compilation | structural |
| **~7.7 ms removed from each doubled frame** at 2.59 Mpx | 2.98 ns/px × 2.59 Mpx (`lumen_tier.dart:63-68`; `docs/PERFORMANCE.md` §3.1). Two instances cost 15.4 ms; one costs 7.7 ms | computed |
| **~12 doubled frames per navigation**, so ~12 full-screen passes removed | 400 ms transition × the 30 Hz paint gate (`ambient_tick_budget.dart:77`) | computed |
| Light mode: one full-screen `ColorFiltered` pass instead of two, during the transition | `lumen_background.dart:102-109`; `docs/PERFORMANCE.md` §3.3 — "one full-screen pass per painted frame … not in any of the per-vsync figures" | structural + computed |
| Tab switches stop fading the aurora in from the app background | `tabSwap` is `Opacity(opacity: t)` from `t == 0` (`eva_motion.dart:987-989`); `AutoTabsRouter` paints one `IndexedStack` child (`auto_tabs_router.dart:467`) | structural |
| The page's rebuild set loses `LumenBackground × 1` | the `/reading` census in `docs/PERFORMANCE.md:83` | structural |
| A settings-driven rebuild stops at `const LumenBackground()` | `Element.updateChild` short-circuits on an identical widget; const widgets are canonical | structural |
| The backdrop's layer sits outside the transition's `Opacity`/`Transform` | `RenderOpacity` is itself a repaint boundary (`proxy_box.dart:884-887`), so the route animation cannot dirty the backdrop's layer | structural |
| Prototype fidelity: the canvas is a sibling of the routes | `eva/redesign.html:498`, `:128` | structural |

**The honest bound.** This is a **navigation-window** win, not a general
frame-rate win. At rest there is one ambient before and after, because
`IndexedStack` paints one tab and the overlay drops the route below once the
transition completes. If the complaint is scroll jank or text layout, this
change does not address it.

**The second honest bound.** The 7.7 ms and 12-frame figures are **computed from
the repository's recorded rates**, not measured on this change. §9.4 is how they
become measured, and until it runs, `docs/PERFORMANCE.md`'s own rule applies: a
number that is none of measured/computed/structural is not written down.

---

## 11. Trade-offs

### 11.1 Architectural

| trade-off | consequence | mitigation |
| --- | --- | --- |
| **One ambient for the whole app** | no per-screen aurora, no per-screen tier, no per-screen scene | no page passes `tier:` today; the scene and the preferences are already app-global. A future screen that needs its own mounts a `LumenBackground` **outside** the scope |
| **`dimFocus` becomes visibly app-wide** | the shared aurora dims, not just `/reading`'s copy | `LumenScene` is already a global count (`lumen_scene.dart:330-346`) and `ReadingPage.dispose` releases it (`reading_page.dart:358-360`). The prototype's `focusDim` is one global flag (`:884`), so this is **more** faithful, not less |
| **`MediaQuery` is the window, not the scaffold body** | on mobile, the aurora does not shrink when the keyboard opens | that is what "fixed background" means. On the Linux desktop there is no difference |
| **The scrim, the dock and the sky stay per-route** | three layers that are siblings in the prototype remain children of a page here | deliberate: `bottomFade` is opt-in and `WitnessSky` is `/reading` only. Hoisting them is a separate change with different semantics |
| **A page can still mount its own `LumenBackground`** | a second ambient is possible if someone ignores the rule | the `tier:` assert catches the common case; a mounted-count gate would need a test, which this task excludes |

### 11.2 Verification

| trade-off | consequence | mitigation |
| --- | --- | --- |
| **No tests are written** | the change ships without a new regression gate | §9.1's gates still run; §9.3's manual script is the behavioural check; the invariant is one assert and one conditional child, both visible in a diff |
| **`test/layer_census_test.dart:354` becomes stale** | its provenance comment says the app's `RenderRepaintBoundary` is `LumenBackground`'s at `lumen_background.dart:219`. That citation is **already stale** — `HEAD`'s file is 255 lines, the working tree's is 131 — and this change moves the node above the router as well | **report it, do not edit it.** A test file is out of scope. The count at rest should be unchanged (three on `/`), but the position is not, and the line was wrong before this change |
| **`docs/PERFORMANCE.md:83` becomes stale** | the census lists `LumenBackground × 1` among the widgets a verse tap rebuilds | **report it, do not edit it.** Documentation is out of scope. The implementing agent's report must name it |
| **`tool/verify_all.sh` may be `FATAL`** | gates 4, 6 and 7 need `test/` and `eva/` | §2 is a human decision. `FATAL` is reported as `FATAL`, never as a pass |

This is the deliberate departure from the repository's §6 red-first protocol.
It is authorised by this task, and it is recorded here so a later reader can see
that the absence of tests was a decision rather than an oversight.

### 11.3 Cost

| trade-off | consequence |
| --- | --- |
| **The `Scaffold` is kept, transparent** | a transparent `Material` paint that draws nothing; all `Scaffold` semantics (`Material`, ink, `SystemUiOverlayStyle`, `SafeArea`) are preserved. Removing it would be a much larger diff for no gain |
| **One extra `ColoredBox`** | it replaces the `Scaffold`'s canvas fill, so it is a wash: one full-screen solid draw either way |
| **The light-mode `ColorFiltered` cost at rest is unchanged** | the transition halves it; the steady state does not. The `u_canvas` fold and the half-resolution option were both declined (`docs/PERFORMANCE.md` §3.3) and are not re-proposed here |
| **`const LumenBackground()` is load-bearing** | if a later edit drops the `const`, every font-step or theme rebuild rebuilds the ambient's `CustomPaint` and `RepaintBoundary` widgets. The state survives, but the rebuild is wasted. The comment in `lumen_backdrop.dart` says so |

### 11.4 Rollback

Revert the four files. The change is additive and has no migration:

- deleting `lumen_backdrop.dart` and its export leaves `app.dart` and
  `neural_scaffold.dart` referring to a missing symbol, so revert all four
  together;
- with the scope gone, every page returns to its local ambient and its opaque
  `Scaffold` — the pre-change behaviour, byte for byte;
- no stored setting, route, or backend payload is involved.

---

## 12. Decisions to record when this lands

1. **The ambient is app-owned.** The repository's decision 168 says "one canvas
   for every screen" (`AGENT_CONTEXT.md:4753-4777`); this change makes it one
   canvas for the **app**, which is the stronger reading of
   `eva/redesign.html:498`. The authority document should be updated in the same
   change, with the measurement that establishes it — not in this plan, and not
   by an agent that has not run §9.4.
2. **`tier:` is app-level.** A per-page tier is now an assert failure. If a
   future screen needs one, the decision is "mount your own ambient outside the
   scope", not "add a parameter back".
3. **The canvas fill lives in `LumenBackdrop`.** It moved from the `Scaffold`,
   and the fallback arm is the reason it cannot move back.

---

## 13. The diff, in one paragraph

Add `LumenBackdrop` and `LumenBackdropScope` in
`lib/core/design_system/effects/lumen_backdrop.dart`; export the file from
`lib/core/design_system/barrel.dart`; wrap the router child in
`lib/app/app.dart`'s `MaterialApp.builder`; and make
`lib/core/design_system/widgets/neural_scaffold.dart` transparent and
ambient-free **only when the scope is present**, with an assert that forbids a
per-page tier under it. Four files, one new. No router change, no transition
change, no shader change, no dependency, no test, no generated code.
