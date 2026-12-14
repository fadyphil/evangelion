# Phase — Polish: UX, Micro-Interactions, Performance

> **Authority:** `docs/agents/AGENT_CONTEXT.md` (§2 scope, §4 forbidden APIs, §6 TDD protocol, §7 gates, §8 constraints). It wins over everything else in this repository, including the outdated `docs/plans/` files (`01-*` through `10-*`), which are **not referenced** here. Only `AGENT_CONTEXT.md` and live code are authoritative for this phase.

---

## 1. Scope

**All seven registered routes** (`AGENT_CONTEXT.md` §2): `/login`, `/` (dock shell: home + library carousel), `/reading`, `/quiz`, `/settings`, `/communion` (cohort board, renamed from `/leaderboard`), `/journey` (profile, added in Task 5.6). `result` is a modal, not a route.

**Not in scope:** backend changes (read-only reference material in `/home/fady/Projects/EvangelionBackend`), new features, new screens, new endpoints, accessibility redesign (explicitly excluded by user), or new dependency additions outside the pinned set in `pubspec.yaml` (`flutter_animate` is pinned exactly; do not upgrade).

---

## 2. Constraints (non-renegotiable)

From `AGENT_CONTEXT.md` §8 + user requirements:

- `core/domain/` and every `features/*/domain/` remain **pure Dart** — no `package:flutter`, no `package:dio`, no `package:http` imports. Mechanically verified by `tool/verify_purity.sh` patterns (`rg` commands in `AGENT_CONTEXT.md` §7).
- **No feature imports another feature.** Shared types live in `core/domain/`.
- **SOLID + clean architecture** — dependency direction strictly inward (`presentation → domain ← data`). Use `dart-flutter-patterns` patterns: sealed `AsyncState<T>` for cubit states, `freezed` for immutable entities, `const` propagation, scoped rebuilds (`ConsumerWidget` isolation).
- **No unnecessary code.** Every new file and line must have a consumer or a gate that needs it. If profiling shows no regression, do not add telemetry pipelines.
- **No new dependencies** outside `pubspec.yaml` approved set (`freezed`, `freezed_annotation`, `flutter_localizations`).
- **No `// ignore:`** in hand-written code. No deprecated APIs (`dart analyze --fatal-infos --fatal-warnings` is the enforcement).

---

## 3. UX Polish — Four Dimensions (all screens)

Using `impeccable` skill commands explicitly (`reference/animate.md`, `layout.md`, `typeset.md`, `delight.md`):

### 3.1 Motion (`impeccable animate`)
- **Route changes:** subtle fade/slide on `GoRouter` navigation (`MaterialPageRoute` or `go_router` custom transition). Use `flutter_animate` (pinned exactly) — not a new package.
- **Button presses:** `flutter_animate` `Animate` on `ElevatedButton` / `TextButton` (scale + opacity on tap, restore on release).
- **Loading states:** skeleton shimmer animation (`Shimmer` from `flutter_animate` or a custom `AnimationController`) for `/reading`, `/quiz`, `/communion` while data loads.

### 3.2 Loading / Error States (`impeccable layout` + `typeset`)
- Consistent skeleton pattern across all 7 screens: `Container` with `Gradient` shimmer, `Row` of placeholder `Text` blocks. Extract to `core/design_system/` shared widget if used in 2+ features (per architecture rule).
- Error states: use `Result`/`Failure` from `core/domain/` (no new abstraction); display `Failure` message with a retry `ElevatedButton`. Typography from `core/design_system/` tokens (`headlineMedium`, `bodyMedium`, `labelSmall`), not hardcoded `TextStyle`.

### 3.3 Typography / Spacing (`impeccable typeset` + `layout`)
- Audit all registered screens against `core/design_system/` tokens and `eva/redesign.html` (design reference only — not a backend authority). Fix spacing inconsistencies (padding, gap) without redesigning surfaces.
- Use `dart-flutter-patterns` `const` propagation (`const Padding(...)`, `const Icon(...)`) to stop unnecessary rebuilds.
- Scoped rebuild isolation (`dart-flutter-patterns` pattern): extract expensive widgets to `StatelessWidget` subclasses so only the changing part rebuilds.

### 3.4 Micro-Interactions (`impeccable delight`)
- **Quiz submit (`/quiz`):** tactile feedback — `HapticFeedback.mediumImpact()` on submit press; visual feedback (`flutter_animate` color pulse on correct/incorrect).
- **Profile (`/journey`) / Board (`/communion`):** subtle interaction states (hover/press where desktop `linux` applies; touch ripple on Android when plugged in). No device-specific branching in domain — pure presentation.
- No new framework dependency: all micro-interaction logic stays in `presentation/` layer (cubit or widget state), never in `core/domain/`.

---

## 4. Performance — Profiling + Monitoring

### 4.1 Profiling (`benchmark-optimization-loop` method: measure → identify → variant → promote)
- **Baseline measurement:** run `flutter run -d linux` (current CI device) and, when the user plugs the Android device (`flutter devices` shows it), run on that target too.
- **Profile command:** `dart:developer` `timeline` / `PerformanceOverlay`. Capture cold-start duration (from `main()` to first `MaterialApp` render) and sustained frame rate during `/reading`, `/quiz`, `/communion` scroll/load.
- **No new gate** (`AGENT_CONTEXT.md` §7) unless profiling reveals a real regression. If a regression is found, the gate is added with the exact command (`dart:developer` profile capture + comparison script), not a percentage gate.
- **Baseline records:** document in this file, not in a new telemetry framework.

### 4.2 Metrics and Monitoring (`PerformanceMonitor`)
- **Location:** `core/common/performance_monitor.dart` (pure Dart, no Flutter framework import — compliant with pure Dart domain rule).
- **API:** `PerformanceMonitor` with `measure(String label)` method. Example call: `PerformanceMonitor.instance.measure('main.dart:bootstrap')`.
- **Usage:** wire at `main.dart` bootstrap only (`main()` to `runApp()`); optionally at `/reading` data load and `/quiz` submit if profiling shows these as hot paths. Do **not** add measurement to every widget — only where evidence points.
- **No telemetry pipeline, no dashboards, no persistent storage.** If profiling shows a real regression, the `PerformanceMonitor` output is the evidence; no framework is needed to interpret it.
- **Android target:** user plugs device when needed (`flutter run -d <android-id>`). Target is 90fps aspiration (user requirement) with cold-start minimal. Since there's no Android device in CI today (`flutter devices` shows only `linux`), this is a manual verification step, not a CI gate.

---

## 5. TDD Protocol (`tdd-workflow` skill)

From `AGENT_CONTEXT.md` §6 + user clarification: **only for logic that needs it**.

### 5.1 Full red-green-refactor required
- `PerformanceMonitor` (`core/common/performance_monitor.dart`): pure Dart measurement computation. Write failing test (`test/core/common/performance_monitor_test.dart`), implement minimum, refactor with test green.
- Any cubit that gets a new state machine (e.g., a skeleton-loading cubit for `/reading` or `/quiz`): use `bloc_test` (`tdd-workflow` reference) with `expect: () => [isA<Loading>(), isA<Success>()]`.

### 5.2 No TDD required (visual / event-only)
- Animation/motion (`flutter_animate`) — visual only.
- Typography/spacing audit — refactor of existing widgets.
- Micro-interactions (`HapticFeedback`, button press) — event-only, no state logic.
- Skeleton widget extraction — presentation-only.

### 5.3 Verification after every change
- `dart analyze --fatal-infos --fatal-warnings` (gate 2).
- `dart format --output=none --set-exit-if-changed lib test tool` (gate 1).
- `flutter test` (gate 6) — must stay green; no regression in test count against `tool/baseline/gates.txt`.
- Coverage floor (`tool/baseline/gates.txt`) — only updated via `tool/verify_all.sh --update-baseline` with explicit justification, never to hide a regression.

---

## 6. Pattern References (`dart-flutter-patterns`)

Use these patterns explicitly for polish-related code:

- **Sealed `AsyncState<T>`** (`dart-flutter-patterns` §2): for any cubit managing loading/success/error states in skeleton patterns.
- **`freezed` immutable updates** (`dart-flutter-patterns` §2): if a new domain model is needed for polish data (e.g., a profile metric stub), use `freezed`, not mutable classes.
- **`const` propagation** (`dart-flutter-patterns` §3): every new widget that doesn't change must be `const`.
- **Scoped rebuilds** (`dart-flutter-patterns` §3): isolate expensive header/footer widgets with `StatelessWidget` subclasses so `ConsumerWidget` only rebuilds the changing part.
- **`Future.wait`** (`dart-flutter-patterns` §2): for concurrent profile/board loads (`/journey` + `/communion`) — only if profiling shows sequential await as a bottleneck.

---

## 7. Architecture Consistency (`flutter-apply-architecture-best-practices`)

- Feature-first clean architecture: `presentation/` (cubit/pages/widgets) → `domain/` (use cases/entities) → `data/` (repositories/models/services).
- No feature-to-feature imports. Shared types in `core/domain/`.
- Repository implementations (`data/`) may use `Dio` / `http`; domain (`core/domain/`) stays pure Dart.

---

## 8. Deliverable Checklist

The four UX dimensions were applied **selectively**, as agreed before the phase
started: `/reading`, `/quiz` and `/communion` carry all four; `/journey` and
`/settings` carry motion, typography and micro-interactions; `/login` and `/`
carry motion, typography and screen data state. Table 8.2 names, per action,
what the reader sees. States that predate this phase were audited and kept
rather than rebuilt — they are shipped behaviour, not new work.

### 8.1 Dimensions in scope, per screen

| Screen | In scope | Evidence |
| --- | --- | --- |
| `/login` | Motion, typography, data state | Route transition `app_router.dart:190`; invalid-submit shake `login_page.dart:726-733`; `AuthState.isBusy` rendered as the CTA's disabled face `login_page.dart:737-753`. |
| `/` (dock shell) | Motion, typography, data state | Dock motion from `EvaMotion`; panel states: `last_light_card.dart:85,95`, `library_carousel.dart:169,181,210`, `streak_chip.dart:166`. |
| `/reading` | All four | Skeleton `reading_page.dart:743`, `ErrorView` `:685`; CTA press and hover `reading_quiz_cta.dart:127,135,180-183`; constants `:75,:99`. |
| `/quiz` | All four | Skeleton `quiz_page.dart:545`, `ErrorView` `:1323`; CTA `ValueNotifier` feedback `:1080-1091`, entrance `:1253-1255`, haptics `:881-889`; result modal `result_sheet.dart:583`. |
| `/settings` | Motion, typography, micro-interaction | Route transition; restore toast `settings_page.dart:186-299`; rows and controls in `workshop_rows.dart`. |
| `/communion` | All four | Skeleton `communion_page.dart:374`, `ErrorView` `:330`; screen entrance `:317-318`. |
| `/journey` | Motion, typography, micro-interaction | Rings `journey_rings_row.dart:48-57`, reduced-motion guards `:74,85`; skeleton `journey_page.dart:423`, `ErrorView` `:393`. |

`/result` is a modal over `/quiz`, not a route, so it is covered by the `/quiz`
row and by its own suite (`test/features/quiz/presentation/widgets/`).

### 8.2 Action → visible state

Every interactive surface now answers the question "did my tap land?" with
something on screen. The rows below are the actions that previously had no
visible answer, plus the pre-existing states that were audited and kept.

| Screen | Action | Visible state | Evidence |
| --- | --- | --- | --- |
| `/login` | Tap **Enter the word** | CTA drops to `EvaButton`'s 45% disabled face for the round trip; duplicate submits are ignored by the bloc | `login_page.dart:737-753` |
| `/reading` | Pointer down on **Take the quiz** | Scale to 0.98, back on release | `reading_quiz_cta.dart:99,182-183` |
| `/reading` | Hover the CTA | Ember fill at 0.14 and rim at 0.7 | `reading_quiz_cta.dart:75,190-207` |
| `/quiz` | Tap **Check**, **Next** or **See results** | Scale to 0.98; medium haptic on check, light on next and results | `quiz_page.dart:215,881-889,1080-1091` |
| `/quiz` | Submit an answer | Verdict haptic fires once and every option card leaves its interactive state | `quiz_page.dart:504-509` |
| `/quiz` | Tap **See results** after the last answer | The result card opens over the quiz, which stays mounted underneath | `quiz_page.dart:933` |
| `/quiz` | Open the result with reduced motion | Card is at its end state immediately: full size, full opacity, no shake | `result_sheet.dart:583` |
| `/communion` | Open the screen | Content fades and rises 12px over `EvaMotion.screen`, or lands immediately under reduced motion | `communion_page.dart:317-318` |
| `/settings` | Change a value, or restore defaults | Value applies on screen; the restore toast names `nocturne defaults restored` | `settings_page.dart:186-299` |
| `/` | Load a panel | Skeleton, then content; failure shows `ErrorView`; empty shows the quiet `StateView` | `library_carousel.dart:169,181,210` |
| `/journey` | Open the screen | Rings animate unless motion is reduced; skeleton while loading, `ErrorView` with retry on failure | `journey_rings_row.dart:74,85`; `journey_page.dart:393,423` |
| All routes | Navigate | Gone-slide transition on every `@RoutePage` | `app_router.dart:190` |

The `/quiz` reduced-motion row holds in the working tree. The file that
carries it is excluded from these commits, because its hunk also contains the
card animation that predates this phase; see §8.4.

### 8.3 Checklist

- [x] Motion (`impeccable animate`): gone-slide on all seven routes; press
      feedback on `/reading` and `/quiz`; entrance on `/communion`; the ring
      animation on `/journey` already honours reduced motion.
- [x] Loading/error skeleton (`impeccable layout` + `typeset`): the existing
      `EvaSkeleton`, `ErrorView` and `StateView` grammar is reused on `/`,
      `/reading`, `/quiz`, `/communion` and `/journey`. No second skeleton or
      error widget was introduced.
- [x] Typography/spacing audit: design-system tokens only; the `textTheme`
      call-site budget and its allowlist rows are unchanged.
- [x] Micro-interaction (`impeccable delight`): press scale, hover wash and
      haptics on the three action screens; the login CTA's busy face.
- [x] `const` propagation + scoped rebuild: the two new feedback sites use
      `ValueNotifier` + `ListenableBuilder`, so the rebuilt subtree is the
      control and not the screen. The quiz CTA's two `setState` allowlist rows
      were deleted and the §13 budget moved from 16 to 14.
- [x] No deprecated API usage (`dart analyze --fatal-infos --fatal-warnings`
      reports `No issues found!`).
- [x] `core/common/performance_monitor.dart` implemented and tested red-first:
      14 tests in `test/core/common/performance_monitor_test.dart`.
- [x] Profiling notes recorded in this file. The measured rows are below; the
      three device-dependent rows are explicitly **NOT MEASURED**, each with the
      command that would fill it.

### 8.4 Gate results

| Gate | Command | Result |
| --- | --- | --- |
| Format | `dart format --output=none --set-exit-if-changed lib test tool` | `561 files (0 changed)` |
| Analyze | `dart analyze --fatal-infos --fatal-warnings` | `No issues found!` |
| Architecture | `bash tool/verify_purity.sh` | `PASSED — all gates exercised and clean` |
| Fixable APIs | `dart fix --dry-run` | `Nothing to fix!` |
| Unit and widget suite | `flutter test` | 175 failures against a recorded baseline of 170 |

The suite delta is fully attributed and contains **no failure caused by this
phase**:

- **Seven entries are new but not ours.** They belong to `eva_button.dart`,
  `schedule_reading_page.dart` and `servant_golden_test.dart`, all edited after
  the 04:09 baseline snapshot (05:17 and 07:05), with tests untouched since
  October 29. `git blame` confirms the `AnimatedScale` in `eva_button.dart` is
  uncommitted user work.
- **Two baseline entries no longer fail, and neither is in these commits.**
  `eva_button_test.dart`'s "positioned over the button box" passes under the
  same user edit that breaks its two ring assertions. `result_sheet_test.dart`'s
  "scale-in JUMPS to the end state" passes with the reduced-motion guard, but
  that guard sits in the same hunk as the card animation it protects, and the
  animation predates this phase and is still uncommitted. The file is therefore
  deliberately left out of these commits; the guard and the animation have to
  land together.
- **One pre-existing failure remains visible.** `setstate_budget_test.dart`
  still reports the stale `selah_card.dart` row; that file was deleted by the
  in-flight Sky/Witness removal, not by this phase.

### 8.5 Pre-existing breakages observed

Two gates could not report a clean run for reasons that predate this phase and
sit outside its scope. They are recorded here so a later reader does not mistake
them for polish regressions.

- **Gate 4a cannot run.** `tool/gates/citation_check.py` is absent from `HEAD`
  (deleted in committed history at `0b3fc51`), while `tool/verify_all.sh:203`
  still loops over it. The aggregate script therefore exits `FATAL` (`2`), which
  means "nothing was checked", not "something failed".
- **Gate 4b reports three orphans.** `ServantColumn`, `ServantFieldPair` and
  `ServantOutcomeBanner` are built and tested but not placed by any page. They
  belong to the in-flight servant portal work (`schedule_reading_page.dart` is
  modified but uncommitted); placing or deleting them is that work's decision.

---

## 9. Verification (without new gates unless regression)

- `dart analyze --fatal-infos --fatal-warnings`
- `dart format --output=none --set-exit-if-changed lib test tool`
- `flutter test`
- `flutter test --coverage` (floor from `tool/baseline/gates.txt` unchanged unless `--update-baseline` with justification)
- `tool/verify_purity.sh` (architecture gates)
- Manual verification on `linux` (current) and Android (when plugged) — record results here.

No new CI job for performance unless profiling reveals a regression; the user explicitly stated this is not a gate-driven phase (`"i'm not doing this for a gate or whatever"`).

---

## 10. Skill References

- `grilling` — used during planning (this phase's decision tree).
- `impeccable` — UX polish commands (`animate`, `layout`, `typeset`, `delight`); load before any UI edit.
- `dart-flutter-patterns` — sealed state, `freezed`, `const`, scoped rebuilds, `Future.wait`, GoRouter patterns.
- `tdd-workflow` — red-green-refactor for `PerformanceMonitor` and cubit state changes only.
- `benchmark-optimization-loop` — bounded measurement loop: baseline → bottleneck → variant → promotion, with evidence recorded.
- `flutter-apply-architecture-best-practices` — feature-first layer enforcement.

---

## Profiling records (Phase 11)

Recorded per §4.1: measurements live here, not in a telemetry pipeline. **Nothing
below is a fabricated number.** The session that produced this section runs
headless (no display, no device attached), so anything that needs a rendered
frame is listed as NOT MEASURED with the exact command that would fill it.

### Measured (headless, reproducible)

| Measurement | Command | Result |
| --- | --- | --- |
| PerformanceMonitor unit suite | `flutter test test/core/common/performance_monitor_test.dart` | **14 tests passed** |
| Bootstrap seam still valid | `flutter test test/app/main_bootstrap_test.dart` | **7 tests passed** |
| Type/lint/deprecation gate | `dart analyze --fatal-infos --fatal-warnings` | **No issues found!** |
| Architecture purity | `bash tool/verify_purity.sh` | **PASSED — all gates exercised and clean** |
| Fixable APIs | `dart fix --dry-run` | **Nothing to fix!** |
| Format | `dart format --output=none --set-exit-if-changed lib test tool` | **561 files (0 changed)** |
| Full suite against baseline | `flutter test` | **175 failures vs 170 recorded**; the delta is explained in §8.4 and contains no failure from this phase |

### NOT MEASURED (requires a display/device, not available in this session)

| Measurement | Why not measured | Command that fills it |
| --- | --- | --- |
| Cold start, `main.dart:bootstrap` wall time | no GUI session; the span prints only under `kDebugMode` at launch | `flutter run -d linux`, read `PerformanceMonitor — 1 measurement(s)` in the console; repeat with `--profile` |
| Sustained frame rate on `/reading`, `/quiz`, `/communion` | needs rendered frames | `flutter run --profile -d linux`, DevTools Performance view, scroll each screen for 30 s |
| 90 fps Android target | `flutter devices` lists no Android device today | `flutter devices`, then `flutter run --profile -d <android-id>` and capture the same screens |

The monitor's only production call site is `lib/main.dart` (`main.dart:bootstrap`,
closed in a `finally`, printed under `kDebugMode`). No widget is instrumented,
because no measurement has shown a hot path yet.

---

*Plan file: `docs/plans/11-polish-phase.md`*

*Created for the Polish Phase. Does not reference outdated `docs/plans/01-*` through `10-*` files; only `docs/agents/AGENT_CONTEXT.md` is cited as authority.*
