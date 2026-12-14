# dead-code-removal.md — the settings layer above `MaterialApp`, and what can actually go

This document inventories everything the app mounts above `MaterialApp`, separates the
mechanism that is **dead** from the mechanism that is **load-bearing**, and states what a
restructure would change and what it would not. It exists because the tree looks tall and
the obvious conclusion — "delete widgets until it is short" — is the wrong one.

The short version, as this document was written: **no dead widgets** in this tree, **six
dead entries** in the settings adapters, and **two structural defects** — the app root was
the publisher of a global event, and `MaterialApp`'s inputs were four nullable mirrors
instead of one record. None of it was a frame cost. The thing that is a frame cost is a
pair of `repeat()`ing controllers that no restructure on this page touches.

**Waves A and B (§8) were executed on 2026-10-25, and wave C on 2026-10-26; all three are
uncommitted.** §2 and §4 describe the tree *after* A and B, §3 keeps wave A's inventory as
the record of what was deleted, and each section says where it is describing something gone.
§12 is wave C's own record, including the number it does **not** move.

> [!IMPORTANT]
> Every claim below carries a `file:line` or a command. Where a claim is a person's
> assertion rather than something a gate enforces, it says so — the rule
> [`CONTRIBUTING.md`](../CONTRIBUTING.md) sets out under "A gate that cannot fail is
> worse than no gate".

## 1. How this was established, and what it rests on

| Question | Method | Result |
| --- | --- | --- |
| Is a declaration dead? | `grep -rn "SettingsScope.of(" lib/` and the equivalent per accessor | zero call sites for `of` and `readingOf`; the other four entries are proved row by row in §3 |
| Are there orphan widgets? | `python3 tool/gates/orphan_widget_check.py` | **92 of 93 reachable**, 1 allowlisted, **0 real orphans** |
| Does it type-check after deletion? | `dart analyze --fatal-infos --fatal-warnings` | **run after waves A and B: `No issues found!`** |
| Does it change frame time? | reasoning from what the framework mounts — an `InheritedWidget` has no `RenderObject` | no; see §10 |
| Does behaviour still work? | **nothing** | **no test suite exists in this tree** — see §1.1 |

Anchors marked *(pre-wave-A)* and *(pre-wave-B)* point into **uncommitted working trees**
and cannot be resolved from git. Pre-wave-A is the 408-line `settings_scope.dart` and the
237-line `app.dart` of 2026-10-25 before wave A; pre-wave-B is the 297-line
`settings_scope.dart` and the same `app.dart` immediately before wave B. The line is a
record of where the mechanism was when it was measured; the mechanism is the claim.

`HEAD` is **not** either of those trees — it is older, still contains `WitnessSettings` and
the sky, and its `settings_scope.dart` is 458 lines. So `git show HEAD:` can confirm that a
mechanism existed (`_SettingsBridge` at `HEAD:lib/app/settings_scope.dart:383`), never that
it sat at the line quoted. Every unmarked anchor resolves against the current tree and is
checkable with `sed -n`.

### 1.1 The gate this refactor actually needs does not exist right now

`test/` is absent from the working tree. The suite that guarded this exact code path is
`test/rebuild_isolation_budget_test.dart`, whose numbers are recorded in
[`PERFORMANCE.md`](PERFORMANCE.md) §2 — **1,236 → 27** widgets for a hue change, **211 →
55** for a verse tap. That budget is the only mechanical statement that the slice
architecture is doing its job, and it cannot run today.

So this document distinguishes two kinds of change, and it never blurs them:

- **Wave A** changed nothing observable; `dart analyze` and the purity gate proved the tree
  still compiles and still obeys the architecture.
- **Wave B** changed the notification path. It passed the same mechanical gates — analyzer,
  format, purity, orphan gate, `dart fix --dry-run` — and **none of those can prove a
  notification still arrives**. It needs a manual run (`flutter run -d linux`) or the suite
  back. That is owed, not done, and §8 records it in the wave's own row.

## 2. What is mounted above `MaterialApp`

`lib/app/app.dart:93-187` builds a stack of ten widgets above `MaterialApp`, counting
`EvangelionApp` itself. Five of them are `Inherited*`, which means they take part in
**build only** — no layout, no paint, no raster.

```
EvangelionApp
└─ SettingsScope                    stateless; key eva-settings-scope
   └─ _SettingsInherited            the handle, for handleOf
      └─ _SliceInherited<RitualSettings>
         └─ _SliceInherited<CommunionSettings>
            └─ ValueListenableBuilder<MaterialSettings>
               └─ NeuralMotionScope          2 AnimationControllers + LumenScene
                  └─ _NeuralMotionScopeInherited   publishes EvaNeuralMotion
                     └─ ValueListenableBuilder<LumenPreferences>
                        └─ LumenPreferencesScope
                           └─ MaterialApp.router
                              └─ EvaTypeScale (builder) → MediaQuery
```

| # | Widget | Job | Per-frame cost |
| --- | --- | --- | --- |
| 1 | `EvangelionApp` (`app.dart:14`, `:22`) | Composition root: resolves the cubit, handle and router, constructs the one `SettingsAdapter` in `initState`, disposes it in `dispose`. It has no settings subscription, no mirror fields and no `setState` for a setting | none |
| 2 | `SettingsScope` (`settings_scope.dart:229`) | Stateless. Publishes the adapter's two slice notifiers and the handle; it owns nothing to dispose | none |
| 3 | `_SettingsInherited` (`settings_scope.dart:351`) | A plain `InheritedWidget` publishing the handle for `handleOf`. It used to be an `InheritedNotifier` over the whole record — that notifier had zero dependents and wave A removed it | none |
| 4 | `_SliceInherited<RitualSettings>` (`settings_scope.dart:370`) | Wakes `/reading` when a ritual field changes (`ritualOf`, one call site) | none |
| 5 | `_SliceInherited<CommunionSettings>` | Wakes `/communion` when veil or podium changes (`communionOf`, one call site) | none |
| 6 | `ValueListenableBuilder<MaterialSettings>` (`app.dart:98`) | Rebuilds when theme, language, font step or reduced motion changes — and nothing else | none |
| 7 | `NeuralMotionScope` (`neural_motion.dart:417`) | Owns the app-wide float clock, the shader clock, the single `LumenScene` and the `AmbientTickBudget`; mounted once so the tickers outlive routes | **the only one up here** |
| 8 | `_NeuralMotionScopeInherited` (`neural_motion.dart:669`) | Publishes the motion bundle. `updateShouldNotify` compares identity and the bundle is `late final`, so it never fires | none |
| 9 | `ValueListenableBuilder<LumenPreferences>` (`app.dart:114`) | Rebuilds when one of the aurora's eleven inputs changes, and passes its `child` through untouched so `MaterialApp` is not rebuilt | none |
| 10 | `LumenPreferencesScope` (`lumen_preferences.dart:208`) | The value `LumenBackground` reads in `didChangeDependencies` | none |

The lumen `ValueListenableBuilder` replaced `_LumenPreferencesPublisher`, a `StatefulWidget`
that called `setState` on a handle announcement and compared the projection by hand; the
material one replaced the four mirrors and the comparison in §5.2.
`_LumenPreferencesPublisher` **was never committed** — it existed only in the uncommitted
pre-wave-B working tree, which is why `git log -S` cannot find it and this document is its
only record.

## 3. The dead inventory

"Dead" here means: **no dependent can ever be woken by it**, proven by call-site grep, not
by intuition. Six entries qualify.

| # | Declaration | Where (pre-wave-A) | Proof | What it costs while it stays |
| --- | --- | --- | --- | --- |
| 1 | `SettingsScope.of()` | `settings_scope.dart:113-150` | `grep -rn "SettingsScope\.of(" lib/` → exit 1, no matches | a 38-line public accessor whose doc describes a call pattern no page uses |
| 2 | `SettingsScope.readingOf()` | `settings_scope.dart:160-162` | `grep -rn "SettingsScope\.readingOf(" lib/` → exit 1 | a public accessor with no caller |
| 3 | `ReadingSettings` typedef | `settings_scope.dart:32` | its only consumers are #2 and #4 | a type whose doc claims a consumer that does not exist |
| 4 | `_SliceInherited<ReadingSettings>` + `_SliceBridge<ReadingSettings>` + `_readingProjection` | `settings_scope.dart:200-201`, `214-217`, `231-242`, `274` | no dependent reads the slice | one `InheritedElement`, one `ChangeNotifier`, one listener, and one projection + comparison **on every settings write** |
| 5 | `_SettingsBridge` | `settings_scope.dart:332-359` | its only consumer is the notifier slot of `_SettingsInherited`, which has zero dependents | one `ChangeNotifier`, one handle listener, and a `notifyListeners` traversal per write, all ending nowhere |
| 6 | `RitualSettings.reducedMotion`, `RitualSettings.selahLengthSec` | `settings_scope.dart:15-21` | no reader of either field on the slice | two fields that make the ritual slice notify for changes no page on that slice reads |

> **Status: removed 2026-10-25.** All six entries are gone from
> `lib/app/settings_scope.dart`, which wave A left at 297 lines (from 408) with nothing
> else in the file changed shape. Wave B then replaced the two surviving bridges with one
> `SettingsAdapter`, taking the file to 384 — a different change, recorded in §6. The
> inventory stays as the record of *what* was dead and *why* it was safe; the `grep` proofs
> are still the evidence, and each of them now returns nothing.

Entry 5 removed the **notifier**, not the widget. `_SettingsInherited` had to stay: it is
how `handleOf` reaches the handle by exact type, and that lookup registers no dependency,
so four call sites in three files keep working while the notifier is gone. The widget is
now a plain `InheritedWidget` carrying one field.

Entry 6 needed its evidence spelled out, because a record field looks harmless. The two
ritual fields that **are** read are `focusDelaySec` and `breathGuide`
(`reading_page.dart:527`, `:814`) — a third, `haptics`, was read at `:504` and `:740`
until the feature was removed in §13. `reducedMotion` is read by the root, not
the ritual slice — `app.dart:112` today (`material.reducedMotion`), and a private mirror of
the same value before wave B — and `selahLengthSec`'s only consumer is `SelahCard`, which is
commented out in this tree — so the preference itself has no production reader, which is a
separate finding this document does not pursue. A change to the selah's length therefore
woke `/reading`, which does not use it — the exact defect the slices were built to remove,
one field at a time.

**What removing all six buys:** two `ChangeNotifier`s, one `InheritedElement`, two
listeners and one projection (`_readingProjection`) removed from the notification path. A
hue drag is up to 105 writes (`settings_local_data_source.dart:167`), so the saving is a few
hundred structural comparisons per drag. **It is not a frame.** See §10.

## 4. The duplication inventory

Five independent subscriptions existed. **One survives.** Each had its own projection of
`UserSettings`:

| Subscriber | Where | Mechanism | Live? |
| --- | --- | --- | --- |
| `_SettingsBridge` | `HEAD:settings_scope.dart:383` | handle → `ChangeNotifier` → whole-record `InheritedNotifier` | **no — wave A deleted it** |
| `_SliceBridge<RitualSettings>` | `HEAD:settings_scope.dart:247` | handle → `ChangeNotifier` → slice `InheritedNotifier` | **no — wave B replaced it** |
| `_SliceBridge<CommunionSettings>` | `HEAD:settings_scope.dart:251` | same | **no — wave B replaced it** |
| `_SliceBridge<ReadingSettings>` | `HEAD:settings_scope.dart:253` | same | **no — wave A deleted it** |
| `_LumenPreferencesPublisher` | pre-wave-B `app.dart:198`, `:206` (never committed) | handle → `setState` → `InheritedWidget` | **no — wave B replaced it** |
| `SettingsAdapter` | `settings_scope.dart:87` | handle → four `ValueNotifier`s, each filtered by `==` | **yes — the only one** |

Four projection functions run over the same `UserSettings` on the same announcement, all in
one place now: `_materialProjection` (`settings_scope.dart:316`), `_ritualProjection`
(`:324`), `_communionProjection` (`:331`), and `LumenPreferences.fromSettings`
(`lumen_preferences.dart:70`). `_readingProjection` was the fourth slice's and went with it
in wave A. Before wave B those projections were split across three subscribers, so one
emission was read three times; now the handle is read **once** per announcement
(`_announced`, `settings_scope.dart:145`) and the four notifiers do the filtering. The
remaining repetition is *four projections*, not four subscriptions, and each answers a
different question — that is the payload, not redundancy.

`SettingsHandle` cannot be the `ChangeNotifier` itself: `lib/app/di/injection.dart` is
Flutter-free, and `injection_test.dart` walks that import graph — the split that
`settings_handle.dart`'s library doc records. So a Flutter-side adapter is required, and
**one** is the right number: `SettingsAdapter` is that one. The pre-wave-B tree had three,
and each of them re-read the same record.

## 5. The two structural defects

Neither is about widget count. Both are about **who owns a decision**.

### 5.1 The app root is the publisher of a global event

The chain **was**:

```
SettingsCubit.stream  →  app.dart listener  →  _handle.announce()  →  3 subscribers
```

Every other seam in this app is wired in the composition root. This one was wired in a
widget's `initState`, which meant:

- settings propagation existed only while `EvangelionApp` was mounted;
- the root had to remain the announcer for the life of the app;
- `dispose` had to cancel a subscription that had nothing to do with the UI;
- a test that mounted a page without the root got no announcements, which is why each
  widget-test harness had to install the subscription by hand — and
  `test/support/settings_harness.dart` recorded the measurement that forced it:
  `/reading`'s stepper moved the knob and not the text, `Expected: <23.18> Actual: <19.0>`.

`navigation_injection.dart` constructs **both** the cubit (`:256`) and the handle (`:267`),
in the one file that is allowed to reach into features
(`lib/app/di/navigation_injection.dart` is exempt from the feature-independence gate,
`app_router.dart`'s doc records why). **Fixed in wave B**, where the composition root owns
the one subscription (`navigation_injection.dart:380`):

```dart
settingsCubit.stream.listen((_) => settingsHandle.announce());
```

- It is a **bare `listen`**, not a held `StreamSubscription`: both ends are
  `registerSingleton`s with process lifetime, so there is nothing to cancel.
  `_clearHomeStateOnSignOut` is the same shape for the same reason — called at `:346`,
  defined at `:433`.
- It sits **after** the registration cascade (`:305-344`), because the cascade is the step
  that can fail: a second `configureNavigation()` throws on its first duplicate
  `registerSingleton`, and wiring first would leave this subscription attached to a cubit
  that was about to be discarded. Register, then wire.
- `announce()` is a plain listener-list call, so the composition root gains no Flutter
  import and `injection_test.dart`'s Flutter-free walk still holds.
- `SettingsHandle.dispose()` was deleted in the same wave. Its only **production** caller
  was `EvangelionApp.dispose` (`HEAD:lib/app/app.dart:327`), and once DI announces, the
  handle is a process singleton with no disposing owner. The disposable object is the
  adapter, and `app.dart` disposes it (`app.dart:76`).

What the move does **not** fix: a widget-test harness that builds its own `SettingsCubit`
and `SettingsHandle` instead of calling `configureNavigation()` still installs its own
`listen` line, because it is composing a partial graph by hand. It now mirrors
`navigation_injection.dart:380` rather than `app.dart` — the seam is in the composition root,
which is the point — but the harness-side copy is test debt, listed in §11.1.

### 5.2 Four nullable mirrors instead of one record

`app.dart` kept four fields whose only job was change detection. `HEAD` carries the same
four (`HEAD:lib/app/app.dart:200`, `:204`, `:208`, `:223`):

```dart
AppThemeMode? _materialThemeMode;
ReadingLanguage? _materialLanguage;
int? _materialFontStep;
bool? _materialReducedMotion;
```

and compared them by hand before assigning all four
(`HEAD:lib/app/app.dart:286-293`). Adding a fifth `MaterialApp` input meant three edits in
two places, and forgetting the comparison meant the input silently never rebuilt. That is
not hypothetical: the fourth field was missing from the guard the first time, and
`app_settings_wiring_test.dart` caught it (`HEAD:lib/app/app.dart:219-222`).

**Fixed in wave B.** The four fields are one record, `MaterialSettings`
(`settings_scope.dart:28`), projected at `settings_scope.dart:316`. `app.dart` builds
`MaterialApp` inside `ValueListenableBuilder<MaterialSettings>` (`app.dart:98`), and the
change detection is `ValueNotifier.value`'s `==` against a record, which compares
structurally. A fifth input is one field on the record, one line in the projection, and one
read in the builder.

The codebase already argued for the idiom in the file next door — `HEAD`'s copy at
`HEAD:lib/app/settings_scope.dart:74`: "the slices are **records**, because a Dart record
compares structurally … so a slice's bridge can ask 'did my slice change?' in one comparison,
with no `==` to hand-write and no `hashCode` to get wrong." The root now uses it too.

## 6. The shape after wave B

```
SettingsCubit ──► settingsHandle.announce()        ← one subscription, owned by DI
                        │
                        ▼  SettingsAdapter: one handle listener, four notifiers
     ┌──────────────────┼──────────────────┬──────────────────────┐
     ▼                  ▼                  ▼                      ▼
ValueNotifier      ValueNotifier      ValueNotifier         ValueNotifier
<MaterialSettings> <RitualSettings>   <CommunionSettings>   <LumenPreferences>
     │                  │                  │                      │
ValueListenableBuilder InheritedNotifier InheritedNotifier     ValueListenableBuilder
rebuilds MaterialApp   (reading page)    (communion page)      → LumenPreferencesScope
```

`_SettingsInherited` did not vanish in this shape: wave A took its notifier and left the
handle, which is the live half (§3, entry 5). `SettingsScope` is now a `StatelessWidget` that
publishes the adapter's two slices and the handle; it owns nothing to dispose.

| | before wave B | after wave B |
| --- | --- | --- |
| cubit → handle wiring | `EvangelionApp.initState` | `configureNavigation` (`navigation_injection.dart:380`) |
| handle subscriptions | 3 | **1** (`SettingsAdapter`, `settings_scope.dart:102`) |
| projections per write | 3 functions in 3 subscribers, plus 4 field reads in the root | **4 functions in one listener**, each notifier then filtering with `==` |
| slices published | 2 `InheritedNotifier` slices + 1 `InheritedWidget` | **2 slices, unchanged**; material and lumen are `ValueNotifier` → builder |
| adapter shapes | 3 (`ChangeNotifier` bridges, `setState`, raw `addListener`) | **1** (`ValueNotifier`) |
| `MaterialApp` inputs | 4 nullable mirrors + a hand-written comparison | **1 record**, compared with `==` |

## 7. What not to do

Each of these has a reason already written down in the code, and none of them is taste.

- **Do not generify the slices into a loop.** The type argument *is* the mechanism —
  `InheritedWidget` dependency granularity is per type (`settings_scope.dart:199`) — and
  a loop over different type arguments needs `dynamic`, which `avoid_dynamic_calls`
  forbids.
- **Do not move the scopes into `MaterialApp.builder`.** It is technically sound (the
  builder sits above the `Navigator`, so every route still sees the scopes) and it would
  make the tree above `MaterialApp` look shorter. It changes no measured number. Churn.
- **Do not make `SettingsHandle` a `ChangeNotifier`.** That puts `package:flutter` under
  `lib/app/di/injection.dart`, which `injection_test.dart` was written to walk and the
  purity gate covers.
- **Do not have `LumenBackground` read `SettingsHandle` directly.** It makes
  `core/design_system` import `lib/app/`, inverting the direction `LumenPreferences`
  exists to keep clean (`lumen_preferences.dart:33-42`).
- **Do not shrink the doc comments to shrink the file.** `settings_scope.dart` was 408
  lines for roughly 150 of mechanism before wave A, 297 after it, and 384 after wave B
  added the adapter and its rationale. That ratio is the house style
  [`CONTRIBUTING.md`](../CONTRIBUTING.md) argues for, and a restructure that deletes
  justification is a regression in this repository even when the code still works.

## 8. The work, in three waves

| Wave | Change | Proof available **today** | Risk |
| --- | --- | --- | --- |
| **A** | Delete the six entries in §3; fix the drift in §9 | **done 2026-10-25** — analyze `No issues found!`; format `0 changed`; `verify_purity.sh` PASSED; orphan gate 92/93, **0 real**; `dart fix --dry-run` `Nothing to fix!` | none — nothing with a dependent read any of it |
| **B** | One adapter, DI-owned `announce`, `MaterialSettings` record in `app.dart` | **done 2026-10-25** — analyze `No issues found!`; format `0 changed`; `verify_purity.sh` PASSED; orphan gate 93 declared / 92 reachable, **0 real**; `dart fix --dry-run` `Nothing to fix!`. **Behaviour is unproven:** no suite exists in this tree, so theme, language, font step, reduced motion and one aurora field still need a manual `flutter run -d linux` pass, or the suite back | **behavioural**; four material writes and three slice writes now travel a different path than before |
| **C** | Demand-driven ambient clocks (`NeuralMotionScope`) | **done 2026-10-26** — analyze `No issues found!`; format `0 changed`; `verify_purity.sh` PASSED; orphan gate 93 declared / 92 reachable, **0 real**; `dart fix --dry-run` `Nothing to fix!`. The proof that matters is a VM-service measurement, §12: the shader clock jumped **+26.6 s** across a hidden window before, **+0.000 s** after | medium, but **not a frame-time change** — the rate is pinned by per-frame eases (§12.1). It is a correctness fix on resume, plus two idle tickers retired |

Waves A and B are independent of C, and B is the only one that changed behaviour. C was
planned as the frame-time wave and turned out not to be one: `neural_motion.dart:146`
(`_startClocks`) still calls `repeat()` on both clocks whenever the app has a window, so
the app asks for a frame every vsync on every visible screen exactly as before. What C
removes is the two clocks *ticking with no window*, and — because `Ticker` fixes its start
time and never resets it for a pause — the whole hidden interval arriving as one frame on
resume. §12 has the numbers, and §12.1 has why the 59.9 cannot move.

## 9. Drift found while measuring

These were wrong **until 2026-10-25**, independent of any restructure. Each is a count that
the sky removal or the slice work left behind. The table keeps the fault and the fix
together, because "it is fixed now" is not a claim a reader can check.

The `Where` anchors are **as found**: correcting the text moved a few lines, so a couple no
longer point at the fixed sentence. The check is `rg` on the quoted phrase — **every one of
them now returns nothing in `lib/`**. `thirty-three` survives only inside the three
historical records the WARNING below names, where past tense makes it an observation rather
than a stale count.

| Claim | Where it was (as found) | What the code says | Status |
| --- | --- | --- | --- |
| "the whole thirty-field `UserSettings`" | `settings_scope.dart:38` (pre-wave-A) | **22** fields — `grep -c "this\." lib/core/domain/entities/user_settings.dart` | **fixed** by *dropping* the count: the sentence is a past-tense record, and a count there rots in both directions |
| "the whole thirty-three-row form" | `settings_scope.dart:100` (pre-wave-A) | the page declares **25** rows in **6** groups | **fixed** — same reason, same edit |
| "`UserSettings` has thirty-one fields; eleven of them are the aurora's" | `lumen_preferences.dart:11` | **22** fields; the aurora's projection is **11** — that half was right | **fixed** → "twenty-two" |
| "[`LumenPreferences`] compares over the ten fields" | `lumen_preferences.dart:229` | **eleven**; the constructor has 11 and `:137` says "All eleven fields decide equality" | **fixed** → "eleven" |
| "seven groups and thirty-three rows" (present tense) | `settings_page.dart:30`, `142`, `333`, `369`, `860`, `994` | **six** `SettingsGroup`s and **25** rows: **21** interactive controls (20 `_SettingRow` + the language segment at `:402`), one action row, one preview line, two static rows | **fixed** at all six, plus `:41` (the per-group table) and `:386` (a second row count) |
| "compare **all thirty fields**" | `settings_page.dart:883` | **22** — the same count as `user_settings.dart` | **fixed** → "all twenty-two fields" |
| "`SettingsScope.of` is a dependent lookup, so …" | eleven comments in seven files: `reading_page.dart` (3), `home_page.dart` (2), `settings_handle.dart` (2), `quiz_page.dart`, `result_sheet.dart`, `communion_page.dart`, `settings_page.dart` | the call sites use `ritualOf`, `communionOf` and `handleOf`; `of` had **zero** callers | **fixed** — each comment now names the accessor its site calls; `of` and `readingOf` are deleted |
| a whole block claiming `/` reads the ritual slice | `home_page.dart:567-583` (pre-wave-A) | the page reads **no** settings at all; `_language` comes from `Localizations` (`:413`) | **fixed** — block deleted |

The last two rows were the dangerous ones. A reader who followed the `of` comments would
have written `SettingsScope.of(context)` and registered a dependency on the whole record —
re-creating the 1,236-widget rebuild the slices exist to prevent. A reader who followed the
`home_page` block would have believed `/` was already on the ritual slice, when in fact the
page had stopped reading settings entirely.

> [!WARNING]
> **Three of the numbers in `settings_page.dart` are historical records and must not be
> "fixed" with the rest.** `:205` ("rebuilt the whole Workshop — thirty-three rows"),
> `:346` ("hand it to thirty-three rows, and the cost of that was measured") and `:868`
> ("thirty-one `SettingsTile`s, sixteen `EvaToggle`s, eight `EvaRangeSlider`s, four
> `SegmentedControl`s") describe the **2026-10 measurement** that produced the 1,236 in
> [`PERFORMANCE.md`](PERFORMANCE.md) §2.1. They were true when measured. Updating them
> would turn a measurement into a guess, which is the one thing that number is not. The
> rule that separates them: **present tense is a claim about the code; past tense is a
> record of an observation.** The three lines still carry the measured numbers, and no gate
> can tell a historical count from a stale one — which is why the rule is written down and
> the lines are cited rather than merely trusted.

### 9.1 Found while auditing, and removed

The selah card is **parked in this working tree** — `selah_card.dart` is commented out
wholesale, 650 of its 712 lines, and nothing mounts it. That made the home screen's amen
toast unreachable: `home_page.dart` still passed `onSelahCompleted` into `_HomeBody`, and
nothing invoked it. No analyzer could see it, because the callback *was* read — as an
argument.

**Removed on 2026-10-25** (a decision, not a side effect of wave A): `onSelahCompleted`,
`_showAmen`, `_amenTimer`, `_amen`, `_toastOverlay`, `kSelahAmenDuration`, the `dart:async`
import that existed only for the timer, and the `overlay:` argument that held the toast.
The page's class doc now records the removal rather than describing a toast that could not
appear. Behaviour is unchanged: the toast could not fire before the deletion either.

Two things deliberately stay. `NeuralScaffold`'s `overlay` slot stays available — it is the
scaffold's, and `/settings` and `/communion` both use it. And `homeSelahAmen` stays in the
ARB files, unread, exactly like the card's other strings (`homeSelahBegin`,
`homeSelahEnd`, …), because the card itself is parked rather than deleted.

One claim named that card as a live reader, and it was fixed in the same change: the
Workshop's who-reads-what table (`settings_page.dart`) now lists the Selah length as read by
**nothing**, and its closing count moved from one inert control to two — `calmMotion` and
`selahLengthSec`, with different causes. The same text lives in `@settingsRitualGroup` in
`lib/l10n/app_en.arb`, so that description was corrected and the localizations regenerated
into `lib/l10n/app_localizations*.dart`; the generated doc comment is the copy a reader of
`AppLocalizations.settingsRitualGroup` actually sees.

Two anchors in that same table were stale independently of the Selah claim — the breath
guide's pointer resolved into `retryFamily`, and the vespers chain pointed at `spike` — and
both were corrected against the tree (`reading_page.dart:828`,
`lumen_preferences.dart:135` → `lumen_scene.dart:309` → `vespers.dart`'s `0.78`).

## 10. What this document does not claim

- **It was not a frame-time win.** An `InheritedWidget` has no `RenderObject`, so nothing
  removed in wave A could appear in a layout, paint or raster trace. Deleting all six moved
  a frame time by approximately nothing.
- **It does not re-measure wave B's numbers.** The **27** and **55** in
  [`PERFORMANCE.md`](PERFORMANCE.md) §2 were measured before wave B and nothing has
  re-measured them since — `test/rebuild_isolation_budget_test.dart` is absent from this
  tree (§1.1). What wave B makes checkable *by reading* is narrower: a lumen-only write
  never reaches `MaterialApp`, because the inner `ValueListenableBuilder`'s `child` **is**
  the `MaterialApp` and Flutter passes a builder's `child` through untouched
  (`app.dart:114-155`).
- **It is not a widget purge.** The orphan gate reports **92 of 93** widgets reachable
  from a root, with one allowlisted and **zero** real orphans. The sky deletion was the
  last widget-shaped removal this tree had.
- **It does not replace the rebuild budget.** Deleting dead code is not evidence that the
  architecture is correct; the budget test was, and it is absent. Waves A and B make the
  tree smaller and the docs true. Neither proves anything about behaviour, and B changed a
  path that no gate here can walk.
- **It does not touch the thing that costs frames — and wave C found that the thing
  assumed to cost them does not, at least not in frames.** `NeuralMotionScope`'s two
  controllers were the suspect; §12 measured the app producing **0** frames while its window
  was hidden, and the **59.9** on a visible screen unchanged by stopping them. What the
  ambient costs is *work per frame* — the shader the paint gate already rations — not
  *frames requested*. §12.1 says why that distinction is not a defect in the plan but a fact
  about the per-frame eases.

## 11. Next steps

1. Waves A and B are run, mechanically green (2026-10-25), and **uncommitted**. Two commits,
   one per wave, is the right unit: A changed no behaviour, B changed the notification path,
   and a revert should be able to name which one it is undoing.
2. **Owed before B can be called done:** the behaviour proof. Either restore `test/` from
   `HEAD` and fix the breaks in §11.1, or take the manual pass in §8's wave-B row. A green
   analyzer is not a green app.
3. Wave C is **done** (2026-10-26) and uncommitted, with its measurement in §12. It did not
   move the frame rate and §12.1 says why no small change to it can — the next wave that
   wants frames has to change the *eases*, not the schedule. The same test debt applies:
   nothing in §12 is a unit test, and `test/` is still absent.

That order mattered for the reason `PERFORMANCE.md` §2.3 records: narrowing the scope is the
precondition for every leaf-level optimization, not its refinement. B was taken after A for
the same reason — doing it the other way would have meant restructuring around two bridges
that did not need to exist.

### 11.1 The test debt wave B leaves behind

`test/` exists in `HEAD` and is deleted in this working tree, so none of this can be run
today. The suite is also **already stale** — it still names removed sky settings — so the
list separates wave-B breaks from pre-existing ones. It is a starting inventory, not a
promise that those are the only failures.

Mechanical, from `SettingsScope`'s new constructor:

| File (in `HEAD`) | Line | Change |
| --- | --- | --- |
| `test/app/settings_scope_slices_test.dart` | `:179` | `SettingsScope(handle: …)` → construct `SettingsAdapter(handle)` and pass `adapter:` |
| `test/support/home_harness.dart` | `:725` | same |
| `test/support/settings_harness.dart` | `:234` | same; the helper must also register `addTearDown(adapter.dispose)` |
| `test/support/settings_harness.dart` | `:179` | `addTearDown(handle.dispose)` → `addTearDown(adapter.dispose)`; `SettingsHandle` has no `dispose` |

Semantic:

- `test/app/settings_scope_slices_test.dart:160-220`, "a DIFFERENT handle replaces the
  bridges": the swap is now expressed as a **second adapter**, not a second handle. Pass
  `SettingsAdapter(first)` and `SettingsAdapter(second)` to the two builds, assert that a
  write on `first` does not rebuild the scope built over the second, and dispose both. The
  property the test was protecting — an old handle's announcements reach nobody — still
  holds and is still worth asserting.
- `test/support/settings_harness.dart:160-180`: the comment says its subscription "IS
  `app.dart`'s LINE". It is now `navigation_injection.dart:380`'s line. The harness still
  needs its own copy because it builds its own cubit and handle (§5.1), but the sentence
  that justifies it must name the right file.
- `test/app/settings_scope_slices_test.dart:13-25`: the header says the scope "now publishes
  four **slices**". It publishes two slices (`ritual`, `communion`) plus the handle; the
  adapter holds four notifiers, of which two feed `InheritedNotifier`s and two feed
  `ValueListenableBuilder`s.
- `test/rebuild_isolation_budget_test.dart` exists in `HEAD`; it is the gate whose absence
  §1.1 records. Restoring it is step 2's first half, and its numbers must be **re-run**, not
  trusted: wave B changed the path that produced them.

Pre-existing, not caused by wave B — listed so the restore does not read as a new
regression:

- `test/app/app_settings_wiring_test.dart:497` calls `SettingsScope.of`, which wave A
  deleted. `of` had no production caller; the test is the only one left.
- **12** files under `HEAD:test/` name `SkyStar*` types and **4** seed the removed
  `kStar*`/`kConstellationsOnKey` preferences (`git grep -ln "SkyStar" HEAD -- test`).
  `test/support/settings_harness.dart:130-135` is one of the four.

Two plan documents under `docs/plans/` still show `addTearDown(handle.dispose)`
(`09-quality-gates.md:198`, `archive/widget-plan.original.md:1492`). They are plans, not
code, and `docs/plans/` has its own owner — recorded here so a reader does not mistake them
for live instructions.

## 12. Wave C, taken: the ambient stops when there is no window

Wave C was planned as the wave that would move a frame time. §8's row said so, and
[`PERFORMANCE.md`](PERFORMANCE.md) §9.3 had already measured **59.9 frames requested a
second on a static home tab**. The measurement taken *before* the change is what redirected
it: the app was already producing **zero** frames while its window was hidden, so there was
no frame there to remove. What it was doing instead was keeping two tickers registered and
then **charging the whole hidden interval to the first frame after resume** — and that is a
defect whether or not it costs a frame.

### 12.1 Why the frame rate could not move

The ambient's state advances **per frame**, not per second. In
`lumen_scene.dart:515-537`:

- the intensity eases by a **constant fraction a frame** — `_ambient += (ambientTarget -
  _ambient) * kLumenAmbientEase`, and `kLumenAmbientEase` is `0.06` (`:35`);
- the hue, saturation and lightness ease the same way, at `kLumenHueEase` = `0.045`
  (`:40`);
- the spike decays per frame.

`delta` reaches `_advance` and is used for **one** thing: the auto-hue's 8°/s drift. The
eases do not take it. So halving the tick rate would not make the same motion cheaper — it
would make **every eased value take twice as long in wall-clock time**, and it would make
the paint gate fire at half its intended rate, because `AmbientTickBudget` is a **divisor
over ticks** (`ambient_tick_budget.dart:62-78`) and the tick rate is its denominator. That
is a rendering change: the suite it would have to move through is 123 golden PNGs under
`HEAD:test/` plus `lumen_scene_test.dart`, which asserts one frame's ease to twelve decimal
places (`lumen_scene.dart:202-206`).

The conversion to per-second eases was already considered and rejected in the tree's own
words — `ambient_tick_budget.dart:48-54`, *"a divergence from the prototype"* — so wave C
did not reopen it.

**The tick rate is pinned, and the honest conclusion is that no wave of this shape can move
the 59.9.** Moving it needs a decision about how the ambient should look when it runs
slower, which is a design change with a deliberate golden re-record — not a scheduling
change, and not one this document can make on the reader's behalf.

### 12.2 The mechanism, read from the SDK rather than guessed

Three facts, each checkable in the installed Flutter SDK's own sources:

1. `SchedulerBinding.handleAppLifecycleStateChanged` calls `_setFramesEnabledState(false)`
   for `hidden`, `paused` and `detached`
   (`packages/flutter/lib/src/scheduler/binding.dart:423-426`). **No frame is produced in
   those states**, and `scheduleFrame` returns early while they hold (`:946-948`).
2. A `Ticker` fixes `_startTime` when it starts and delivers `timeStamp - _startTime` to
   the callback (`packages/flutter/lib/src/scheduler/ticker.dart:277-278`). Only `stop()`
   clears it (`:241`) — a scheduler pause does not, and an **active** ticker is never
   stopped by one. The first tick after the window returns therefore carries **the entire
   hidden interval**.
3. `TickedLumenClock` absorbs a collapsed raw reading into `_offsetSeconds`
   (`lumen_clock.dart:252-257`), and `seconds` reads — and therefore folds — on every call
   (`:284-289`). A jump that arrives as one tick is **permanent**, not a one-frame glitch.

**And the two controllers were never stopped.** `SchedulerBinding.transientCallbackCount`
stayed at **2** across the hidden window: that is what a registered ticker looks like when
the scheduler has stopped calling it.

### 12.3 The measurement, before

Taken on the pre-fix tree through the VM service — `flutter run -d linux --debug
--dart-define=PERF_TRACE=true`, driven by `handleAppLifecycleStateChanged` and read with
`evaluate` against the `_NeuralMotionScopeState` instance:

| the app is | `_motion.lumen.seconds` | `float.value` | `transientCallbackCount` |
| --- | --- | --- | --- |
| `resumed` | — | — | 2 |
| `hidden`, at the transition | **75.616664** | 0.7808332 | **2** |
| `hidden`, later | **75.616664** (no frames, so frozen) | — | **2** |
| `resumed`, first read | **102.216663** — **+26.600** | 0.1116665 | 2 |

**26.6 s of wall time in the background became 26.6 s of shader time in a single frame.**
The float clock jumped too, and the shape of *that* is the proof it was wall time and not
noise: `0.7808332 + 26.6/20 = 2.1108`, mod 1 = **0.1108**, against the **0.1116665** that
was read — the fourth decimal is the rounding in "26.6 s", and the coincidence is the
argument.

Frames produced during the hidden window: **0**. That is true before the fix as well as
after, and it is the number that says this was never a frame-rate problem.

### 12.4 The fix

One file, `neural_motion.dart`:

- `_enabled` (the reader's motion answer) and `_visible` (the app has a window) are two
  fields, and `_shouldRun => _enabled && _visible` (`:138`) is the single predicate both
  setters consult. **One predicate, not two decisions** — two setters that each decided for
  themselves would disagree the first time a reader toggled reduced motion while the app was
  hidden, and the disagreement would be a ticker running under a window that draws nothing.
- `_startClocks` and `_stopClocks` (`:146`, `:157`) guard **per clock** with
  `isAnimating`, because `repeat()` on a running controller restarts its simulation and
  resets the ticker's elapsed reading — which would make the clock fold a phase it did not
  need to fold.
- `setVisible` (`:378`) stops the clocks **without** touching the reduced-motion hold;
  `setAnimationsEnabled` (`:326`) now defers its restart to `_shouldRun` instead of starting
  unconditionally.
- `NeuralMotionScope`'s `State` registers its `WidgetsBindingObserver`
  **unconditionally** (`:622`), implements `didChangeAppLifecycleState` (`:626`), and
  `_visibleFor` (`:609`) treats `resumed`, `inactive` and `null` as visible.
- The bundle is constructed **visibility first** (`:591`), for the same reason the
  reduced-motion hold is stated at construction: a scope built while the app is in the
  background must not start a ticker whose first tick will carry the interval.

**`inactive` runs on purpose.** On desktop that is a window that lost focus while it is
still on screen; freezing the aurora behind another window would be a visible change for no
saving, because the scheduler is still producing frames for it.

### 12.5 The measurement, after

Same command, same probes, on the fixed tree:

| | before | after, cycle 1 | after, cycle 2 |
| --- | --- | --- | --- |
| `transientCallbackCount` at `hidden` | **2** | **0** | **0** |
| frames produced in the hidden window | 0 | 0 | **0** (8 s) |
| `_motion.lumen.seconds` at `hidden` | 75.616664 | 74.88333 | 87.316663 |
| `_motion.lumen.seconds` while hidden | 75.616664 | 74.88333 | 87.316663 |
| `_motion.lumen.seconds` after `resumed` | **102.216663** (+26.600) | **74.916663** (+0.033) | **87.316663** (**+0.000**) |
| `float.value` at hide → resume | 0.7808332 → 0.1116665 | 0.7441665 → 0.7466665 | — |

**The clock resumes where it stopped.** Cycle 1's **+0.033 s** is the two frames that ran
between the `resumed` call and the read — not the hidden interval, and not a rounded zero.
Cycle 2's read landed before the next frame, and the delta is exactly **0.000**.

The reduced-motion half was checked on the running instance rather than argued:

| step | `_enabled` | `_visible` | `seconds` | `transientCallbackCount` |
| --- | --- | --- | --- | --- |
| `setAnimationsEnabled(enabled: false)` while visible | `false` | `true` | **0.0** | **0** |
| then `setVisible(false)`, `setVisible(true)` | `false` | `true` | **0.0** | **0** |
| `setAnimationsEnabled(enabled: true)` | `true` | `true` | 96.899996 | 2 |

A hide/show cycle does **not** restart a clock the reader asked to keep still, and restoring
motion resumes from the pre-hold reading rather than from zero. That is `_shouldRun` doing
the work it exists for, observed rather than asserted.

### 12.6 What this does not prove

- **It is not a unit test.** `test/` is absent (§1.1), so nothing in this section runs in a
  gate. The evidence is a live VM-service session; a reader can repeat it, but only by
  relaunching the app and issuing the same `evaluate` calls.
- **It is one platform, and the transition was dispatched rather than performed.** The
  hidden state came from `WidgetsBinding.instance.handleAppLifecycleStateChanged(hidden)`
  — the same entry point the platform message handler calls — and **no window was actually
  minimised** in either run. The old and new trees were driven by the identical call, so the
  comparison is sound. That a desktop minimise arrives as `hidden` is `dart:ui`'s own
  definition of the state — *"it has been minimized or placed on a desktop that is no longer
  visible"*, `AppLifecycleState.hidden` — not an observation from this run. A phone's
  lifecycle puts `inactive` and `paused` in different places, and this code deliberately
  **runs** on `inactive`; whether that is right on Android and iOS is unmeasured.
- **It does not move the 59.9**, and §12.1 says why nothing of this shape can. If a later
  wave wants frames, it has to change what a frame *does* — the eases, the paint divisor, or
  the prototype's per-frame constants — and re-record the goldens.
- **It does not close §11.1.** Wave B's behaviour and wave C's are both unproven by a suite
  in this tree.

## 13. The haptics left whole, and they took a setting with them

The ritual haptics were removed on 2026-10-26, after waves A–C. The change is a **removal of
the feature**, not of its platform call: a vibration that "still ships, switched off" owns a
field, a storage key, a Workshop row, an ARB string and seven call sites, and every one of
them has to be reasoned about whenever the settings shape moves.

**What went:**

| | removed |
| --- | --- |
| the vocabulary | `core/domain/entities/ritual_haptic.dart` — `RitualHaptic`, `HapticImpact` and `hapticImpactFor` |
| the platform call | `core/design_system/effects/ritual_haptics.dart` — `fireRitualHaptic`, the only file that named `HapticFeedback` |
| the quiz's mapping | `features/quiz/domain/answer_haptic.dart` — `answerHapticFor` |
| the setting | `UserSettings.haptics`, `RitualSettings.haptics`, `SettingsCubit.setHaptics`, and `kHapticsKey` (`eva.ritual.haptics`) |
| the UI | the Workshop's Haptics row (`eva/redesign.html:689`), and the Daylight row's `(bool, bool)` record — it existed only to read the haptics switch beside the theme |
| the strings | `settingsHaptics` in both ARBs, and the haptics clauses in `@settingsRitualGroup` and `@settingsRestoreDefaults` |
| the call sites | **seven in five files**: the dock's tab, the two `Aa` steps, the bookmark, the daylight toggle, the haptics switch itself, the quiz's graded edge, the result sheet |

**The counts that moved, and the commands that say so.** `UserSettings` is **21** fields
(`rg -c "^  final " lib/core/domain/entities/user_settings.dart` → 21) and the local data
source owns **21** keys (`rg -c "^const String k" …settings_local_data_source.dart` → 21),
from 22 and 22. `/settings` is **24** rows and **20** interactive controls, from 25 and 21,
and focus & ritual is **six** rows, from seven.

**Two comments stopped being stale.** `login_page.dart` and `leaderboard_row_tile.dart` both
recorded that "this app ships no haptics anywhere". That was false from Phase 7 until this
change, and it is true now: `grep -rn "HapticFeedback(" lib/` returns nothing.

**What was deliberately not touched.** `features/home/presentation/widgets/selah_card.dart`
still names the haptics in prose and in two commented-out calls: the whole file is commented
out, it belongs to no library, and editing a parked plan-file to remove references to a
deleted type would make it harder to read as the plan it is. `docs/DRIFT.md` and
`docs/superpowers/plans/` are records of what was true when they were written, and
`tool/baseline/gates.txt`'s prose describes the tree the coverage floor was recorded
against — none of the three is a live instruction.

**A device that ran a build with the switch keeps an orphan key.** Nothing reads or writes
`eva.ritual.haptics` now, and nothing removes it: a migration whose only job is to delete a
`bool` is new code for no behaviour. The key is inert, and a later schema change may drop it
along with anything else it supersedes.

**What this does not prove.** `test/` is absent (§1.1), so the analyzer is the only
mechanical evidence. The suite at `HEAD` names the removed types and has to be repaired
before it can run again.

Six files are **dedicated** to the feature and must be deleted rather than edited:
`test/core/design_system/effects/ritual_haptics_test.dart`,
`test/core/domain/entities/ritual_haptic_test.dart`,
`test/features/quiz/domain/answer_haptic_test.dart`,
`test/features/quiz/presentation/pages/quiz_haptic_test.dart`,
`test/features/reading/presentation/pages/reading_haptics_test.dart` and
`test/features/settings/presentation/pages/settings_haptics_test.dart`.

The rest need edits, and the pattern is the same everywhere — a field, a key or a row that
no longer exists: `test/app/settings_scope_slices_test.dart` (`ritual.haptics`),
`test/arabic_typography_test.dart:1116` (`ar.settingsHaptics`),
`test/core/domain/entities/user_settings_test.dart`,
`test/core/domain/repositories/settings_repository_test.dart` (`kHapticsKey`),
`test/features/settings/data/settings_local_data_source_test.dart`,
`settings_single_writer_test.dart` and `settings_write_diff_test.dart` (the key list and the
per-key round-trip table), `settings_cubit_test.dart` (`setHaptics`, the restore list),
`settings_accessibility_test.dart`, `settings_page_test.dart`, `workshop_page_test.dart`,
`test/l10n/app_localizations_test.dart` and `test/support/settings_harness.dart`. Any
assertion that counts the settings fields, keys or rows moves with them — 21 fields, 21
keys, 24 rows. The two `selah` test files at `HEAD` also name `hapticsEnabled`, but they
belong to the parked widget, not to this removal: whoever un-parks
`features/home/presentation/widgets/selah_card.dart` has to decide whether the haptics come
back with it.
