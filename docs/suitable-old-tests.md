# suitable-old-tests.md — which of the deleted suite still earns its place

`test/` is absent from the working tree, and `HEAD` still carries it: 263 Dart
files, about 126,000 lines, and 123 golden PNGs. This document decides which of
those files still describe the app that exists today, which need repair before
they can run, and which are not worth bringing back at all.

The production tree is the fixed reference. Nothing deleted from `lib/` returns
because a test misses it. A test either fits the code or it is dropped.

The verdicts rest on a static comparison against today's `lib/`: every import
resolved against the current file set, every feature removal recorded in
[`dead-code-removal.md`](dead-code-removal.md) taken as permanent, and every
screenshot capture counted. **No restored test has been run.** Nothing here
claims a green suite, and the appendix says which verdicts came from a
mechanical check and which from reading the file.

The headline: **161 keep, 49 adapt, 53 drop.**

Section 9 records the instruments outside `test/` that move with it: one gate
deleted with its subject, one selftest deleted with its gate, one kept and
tracked against an adapted test, and one adapted to a suite that is not here yet.

## 1. The bar

A test earns its place only if all three hold.

1. It asserts a decision the app makes — a rule, a transition, a mapping, a
   guard, a failure path.
2. It fails when that decision changes, and passes for the right reason.
3. It runs without a device, a network, or a committed image.

That gives three tiers, and only the first two are in scope.

**Logic tests** are pure Dart: entities, use cases, mappers, the error mapper,
the identity headers, role and route resolution, cubits. They are the cheapest
to run, the least likely to rot, and the majority of the value in the old suite.

**Logical UI tests** pump a widget and assert what a user could decide or
observe: which of loading, error, empty and success renders; whether a control
is enabled; what a screen reader announces; where a guard sends an unauthorised
role; whether a tap reaches the row under it. They are worth their cost because
a broken one names a broken screen.

**Appearance tests** assert that the drawing did not change. Goldens, pixel
geometry, text-scale matrices, layer censuses, paint-reuse counts and rebuild
counters all live here. They are not worthless, but they answer a different
question from "does the app work", and they are the layer that costs the most to
keep alive. This suite keeps one of them, and only because it guards an
architecture that has no other mechanical proof.

A fourth kind sits outside that ladder: the **source-scanning gate**. It reads
`lib/` as text and asserts a rule — the barrel exports what exists on disk, no
raw colour literal escapes the tokens, every interactive widget carries a focus
ring. It cannot see a bug, but it can see a rule being broken, and it costs
milliseconds. Those are kept, because a rule that lives only in a comment is not
a rule.

A test that restates a constant is not a test of the app; it is a copy of the
app. Several token files are mostly this, and the verdicts below say so where it
matters.

## 2. Two rules that do not bend

**`lib/` is read-only.** This is a test plan, not a refactor. A restored test
that fails because the app changed is a test that has not been adapted yet, and
the fix belongs in the test. If a file cannot pass without editing `lib/`, it is
dropped and the appendix says so. No restored test is a reason to change a
signature, re-add a widget, or move a member.

The corollary is the one that matters here: the removals are permanent, so the
seventeen feature files are gone rather than parked. A test that needs
`SkyEntry` back is a request to restore a feature, and this document is not that
request.

**Comments only where the code cannot speak.** The old suite is 26% comments —
32,937 of 126,385 lines, and 24,642 of those lines sit in the 210 files this
document keeps or adapts. Restoring them verbatim would also put back 659
`file.ext:NNN` citations and 702 bare line references across 115 files, and the
citation gate scans `test/`: it cannot resolve a single one of them while the
prototype is absent, which it is.

Strip them on the way in. A comment earns its line only by stating a constraint
the code cannot — why an assertion uses `same()` and not `equals()`, why a
constant is that number, what a fake deliberately does not model. Delete
narration, banners that restate the test name, and every citation. If a test
needs a paragraph to explain it, the test is what should be rewritten.

## 3. What the removals already decided

**Forty-one files fail to import at all** against today's `lib/`. That is the
honest measure of how stale the suite had already become before it was deleted —
the deletion did not create most of this.

The rows overlap: a file that imports two deleted features is counted twice.

| Removed from `lib/` | Files it touches | Dropped | Repaired |
| --- | --- | --- | --- |
| The sky feature, `SkyScope`, and the star field | 26 | 14 | 12 |
| `WitnessSky` | 1 | 0 | 1 |
| Ritual haptics | 22 carry the setting in code | 9 | 13 |
| `SelahCard` | 9 | 6 | 3 |
| The journey sky line | 3 | 1 | 2 |
| `eva/redesign.html` | 8 read it at test time | 6 | 2 |
| `SettingsScope(handle:)` and `SettingsHandle.dispose` | 3 | 0 | 3 |

Two consequences are worth stating plainly.

**The haptics count is the widest.** Only six files are dedicated to the
feature, but twenty-two carry the setting in code — an entity field, a cubit
writer, a settings row, a harness default. Those are not haptics tests; they are
settings tests that happen to exercise a field which no longer exists. Thirteen
survive with that field removed, and dropping them would have cost real coverage
of the settings layer.

**The prototype is load-bearing for two files that are otherwise sound.**
`library_catalogue_local_data_source_test` and `lumen_dock_test` each read
`eva/redesign.html` for a handful of assertions and test real behaviour
everywhere else. Those assertions go; the files stay.

## 4. The verdicts

| Verdict | Files | Meaning |
| --- | --- | --- |
| **Keep** | 161 | The test still describes today's app. Import-path edits at most. |
| **Adapt** | 49 | The behaviour is still real; the spelling is not. |
| **Drop** | 53 | 17 for removed features, 6 screenshot-only, 30 measurement fixtures, matrices and prototype readers. |

Three patterns are worth calling out because they are not obvious from the file
names.

**Most "golden" files are behaviour suites with a few screenshots attached.**
`eva_button_test` has 55 tests and 6 goldens; `controls_test` has 51 and 10. The
verdict on those is Adapt: delete the `matchesGoldenFile` calls and keep the
rest. Sixteen files are in that group. Six files exist only to serve the
screenshots, and only those are dropped whole — including `journey_golden_test`,
whose name does not say "golden-only" but whose eleven groups are all captures.

**The two `focus_ring` files are alive.** The focus ring moved into
`eva_ink.dart`, which the barrel exports, so the spec and the gate both still
compile. They are the cheapest accessibility guard in the suite.

**One measured budget survives.** `rebuild_isolation_budget_test` is the only
file that counts something and asserts the count, and section 5 says why.

## 5. What to restore, in order

Each wave is independently useful and independently green. Stop after any wave
and the suite is coherent.

### Wave 1 — pure logic

No widget binding, no fakes beyond a repository. This is the largest value per
line and the safest to restore.

- `core/common`: result, failure, failure equality, app config, cycle phase,
  secret masking.
- `core/domain/entities`: every entity test except the sky and haptics ones.
- `core/domain/usecase`.
- `core/network`: the API error mapper and the identity headers.
- `core/navigation`: app routes, auth status, landing route, role access.
- `core/diagnostics`: frame stats and the frame timing recorder.
- Every mapper: the five under `reading/data/mappers`, the leaderboard mapper,
  the leaderboard regex-reuse test, and the servant mappers.
- Feature domain: leaderboard ranking, reading focus, breath guide, journey
  rings, settings clamps, quiz use cases, auth use cases, greeting period.
- `l10n/l10n_test`.

### Wave 2 — cubits

`bloc_test` and `mocktail` are already declared. Restore the auth bloc, home
bloc, quiz bloc, reading cubit, leaderboard cubit, settings cubit, and the three
servant cubits. The settings cubit needs the sky and haptics cases removed; the
rest need nothing.

This is the wave that pays for itself first, because a cubit test is the only
thing that states what a state machine is supposed to do.

### Wave 3 — logical widget tests

Screens, in the order their behaviour matters: auth, reading, quiz, communion,
settings, servant, journey, home.

Restore the accessibility tests with the page tests. They assert semantics,
labels and announcements, which is behaviour, not appearance — and they are the
only tests in the old suite that would catch a screen becoming unusable with a
screen reader.

`reading_glyph_test` and `journey_glyph_test` stay: they assert that Arabic
shaping produces joined forms, which is a correctness claim about the script,
not a measurement of a box.

`leaderboard_overflow_test` stays as the suite's single overflow check. It pumps
one screen at three widths with a full board, an empty board and a failure, and
fails on a `RenderFlex` overflow. That is a bug a user sees, and one such test
covers the class.

### Wave 4 — the structural guards

These scan the source instead of rendering it. They are kept because each one
encodes a rule the code must obey, and a rule that is only in a comment is not a
rule.

- **`rebuild_isolation_budget_test`** — the one measured budget worth keeping. It
  states that a settings write does not rebuild the whole app, which is the
  entire reason the slice architecture exists. It imports the deleted
  witness-sky widget and must have that import removed; its recorded numbers
  must be re-measured, not trusted.
- **`barrel_test`** — the design system is one import surface, and this proves
  it exports exactly what exists on disk and nothing from a feature.
- **`text_theme_callsite_test`** — every text style comes from the theme.
- **`no_identical_on_converted_types_test`** — a converted type is compared by
  value, never by identity.
- **`no_colour_literals_test`** — no raw colours outside the tokens.
- **`focus_ring_gate_test` and `focus_ring_resolver_test`** — every interactive
  widget carries the ring, and the ring is one comparable value.
- **`keystroke_taker_check_test`** — no cubit behind a controlled field has a
  writer that can refuse.
- **`injection_test`** — dependency injection stays Flutter-free. This is the
  test that keeps the composition root honest, and it is the reason
  `SettingsHandle` cannot become a `ChangeNotifier`.

### After every wave — re-record the floor

Each wave ends with `tool/verify_all.sh --update-baseline`. See section 8.

## 6. What is not coming back

- **Goldens.** Six files exist only to serve the screenshots and go entirely;
  sixteen mixed files lose their `matchesGoldenFile` calls and keep their
  behaviour tests. A golden proves the pixels did not change, and re-recording it
  is one command that erases the proof. With no device farm, one platform, and a
  design still moving, that trade is not worth making.
- **Pixel geometry.** Six files measure rendered box sizes, and four of them
  read the deleted prototype to do it.
- **Text-scale matrices.** Eight files pump a screen at many scales. The only
  real bug class in that set is overflow, and `leaderboard_overflow_test` keeps
  that check.
- **Viewport matrix, layer census, painter repaint, setstate budget, ticker
  census, glass blur budget, paint reuse.** All are instruments. Each was worth
  building once, to answer a question that has now been answered. Keeping them
  means keeping their fixtures alive, and several of those fixtures were the
  deleted sky widgets.
- **The Arabic typography mega-test.** Four thousand four hundred lines of
  per-screen text measurement. The durable claims inside it — the bundled fonts
  load, and Arabic text joins — survive in `font_loading_test` and
  `reading_glyph_test`.
- **`css_reference` and `eva_motion_test`.** They parse `eva/redesign.html`,
  which no longer exists.
- **The sky, haptics, selah and witness-sky tests.** The features are gone.

## 7. Code that no old test covers

Three widgets were added after the suite was written, and one wiring change has
no test at all. These are the gaps a restored suite does not close.

- **`state_view.dart`** — the shared loading, error and empty view. It needs the
  four states, the action callback, and the compact variant. Every screen that
  renders a failure now goes through it, so it is the highest-value new test.
- **`eva_ink.dart`** — the focus ring spec. The old resolver test adapts onto
  it, so this is nearly free.
- **`lumen_backdrop.dart`** — the backdrop and its scope. It needs the child
  rendering without a loaded program, and the scope lookup returning null
  outside a provider.
- **The settings announcement path.** The subscription that turns a cubit write
  into an adapter notification now lives in the composition root. No old test
  covers it, because the old suite installed that subscription by hand. One test
  should assert that a write reaches the adapter, and one that a disposed
  adapter stops listening.

## 8. The coverage floor

`tool/baseline/gates.txt` records **4030 tests, 99.13% coverage, 99 uncovered
lines**, measured against the suite this document is triaging. Those numbers are
not reachable by any partial restore, and they are not a reason to restore files
that should not exist.

Do not lower the floor to make a partial suite green. **Re-record it at the end
of every wave**, with `tool/verify_all.sh --update-baseline`, once that wave's
files are restored and green. Each wave is a deliberate, reviewed change, so the
floor tracks the suite as it grows instead of sitting red for the whole restore;
the command prints the old and new values, so each move lands in the commit as a
decision with a diff.

The floor is an uncovered-line budget rather than a percentage on purpose. A
percentage widens itself as the code grows, and it cannot tell a regression from
a new file.

**Until wave 1 lands, gates 6 and 7 are red, and that is the honest state.** The
suite is absent, so `flutter test` has nothing to run and the recorded floor
describes a tree that is not here. A red gate 7 during that window is not a
regression and must not be silenced by editing the baseline; the first
`--update-baseline` is wave 1's last step.

## 9. The gates this document moves

The restore is not only a test decision. Four instruments outside `test/` were
anchored to files this triage drops, and each is deleted, kept, or adapted —
never left red for a reason nobody can act on.

**`tool/gates/citation_check.py` — deleted.** It resolved every `X.tsx:NNN` and
`redesign.html:NNN` claim against a file under `eva/`, and `eva/` is gone. With
its subject removed it could only FATAL, and a gate that cannot run is not a
gate. Its step in `tool/verify_all.sh` and its arm in
`tool/verify_gates_selftest.sh` went with it, so gate 4 is
`orphan_widget_check.py` alone and the selftest is down to 17 sections and 30
controls. **`lib/` still carries 55 `redesign.html:NNN` citations across five
files** — `journey_rings_row.dart` (20), `eva_motion.dart` (27), `vespers.dart`
(3), `icon_action_button.dart` (1), `library_catalogue_repository.dart` (3).
They are recorded here as cleanup; `lib/` is read-only within this change.

**`tool/arabic_tofu_selftest.sh` — deleted.** It proved
`test/support/arabic_typography_gate.dart` could fail, and the Arabic typography
mega-test is a Drop in section 6. A negative control for a gate nobody restores
is dead weight, and the two durable claims it protected survive in
`font_loading_test` and `reading_glyph_test`.

**`tool/nct_selftest.sh` — kept, and it must track the adapted test.**
`no_identical_on_converted_types_test` is an Adapt, and its exemption table is
keyed by test names inside `app_settings_wiring_test`. When that table is
rewritten, the selftest's planted violations must be re-pointed at the new
names in the same change; a selftest that plants a violation into a table the
gate no longer reads proves nothing.

**`tool/verify_gates_selftest.sh` — adapted to the missing suite.** Sixteen of
its 30 controls plant a violation into a test file: the blur budget, setState,
mirrored controller, keystroke, `textTheme`, ticker, painter, settings write and
layer census gates. All nine subject files are in the deleted tree, and a
missing subject made two controls report **"proven able to fail" for the wrong
reason** — `flutter test` failed because the file was absent, and the
"not reported" half passed vacuously. A control now records `NOT RUN` when its
subject is absent, the summary names each one, and the script exits **3**
(INCOMPLETE) rather than 0. It becomes whole automatically as waves 3 and 4 land
those files.

## 10. Appendix — every file

One row per old test file, in path order. `Keep` means suitable today, `Adapt`
means repair the spelling, `Drop` means leave it out.

The third column is mechanical wherever the break is an import or a golden: it
names the deleted file the test reaches for, or counts the captures to delete.
Where the break is not an import — a rewritten composition root, a changed flow,
an exemption table keyed by test names — the note was written by reading the
file. `No dead imports; no API break found.` is the mechanical pass, and it is
the only claim it makes: the file compiles against today's `lib/`, not that it
still passes.

| File | Verdict | What it needs |
| --- | --- | --- |
| `test/app/app_settings_wiring_test.dart` | **Adapt** | Drop the sky cases; `SettingsScope` now takes an adapter. |
| `test/app/app_test.dart` | **Adapt** | The composition root was rewritten. |
| `test/app/di/injection_test.dart` | **Adapt** | The composition root was rewritten. |
| `test/app/di/navigation_injection_test.dart` | **Adapt** | Drop the sky route and scope. |
| `test/app/main_bootstrap_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/app/neural_motion_scope_placement_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/app/router/app_router_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/app/router/auth_guard_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/app/router/dock_shell_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/app/router/role_guard_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/app/router/tab_ticker_gate_test.dart` | **Adapt** | Drop the selah ticker case. |
| `test/app/settings_scope_slices_test.dart` | **Adapt** | `SettingsScope(adapter:)`; drop the haptic slice. |
| `test/arabic_typography_test.dart` | **Drop** | Per-screen text measurement, 4,400 lines. |
| `test/core/common/app_config_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/common/cycle_phase_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/common/failure_equality_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/common/failure_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/common/freezed_structural_equality_test.dart` | **Adapt** | Drop the sky types. |
| `test/core/common/no_identical_on_converted_types_test.dart` | **Adapt** | Its exemption table is keyed by test names that move. |
| `test/core/common/result_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/common/secret_masking_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/barrel_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/css_reference_test.dart` | **Drop** | Parses the deleted `eva/redesign.html`. |
| `test/core/design_system/effects/ambient_tick_budget_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/effects/gold_flecks_test.dart` | **Adapt** | Delete 1 golden capture; keep the rest. |
| `test/core/design_system/effects/lumen_background_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/effects/lumen_canvas_paint_reuse_test.dart` | **Drop** | Asserts a `Paint` object is reused. |
| `test/core/design_system/effects/lumen_canvas_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/effects/lumen_preferences_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/effects/lumen_scene_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/effects/lumen_uniforms_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/effects/neural_motion_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/effects/no_colour_literals_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/effects/ritual_haptics_test.dart` | **Drop** | Haptics are deleted. |
| `test/core/design_system/motion/eva_animate_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/theme/eva_theme_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/tokens/eva_colors_test.dart` | **Adapt** | Drop the `redesign.html` assertions. |
| `test/core/design_system/tokens/eva_elevations_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/tokens/eva_motion_test.dart` | **Drop** | Durations read from the deleted prototype. |
| `test/core/design_system/tokens/eva_motion_transition_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/tokens/eva_radii_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/tokens/eva_spacing_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/tokens/eva_typography_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/tokens/sticker_palette_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/tokens/text_contrast_gate_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/chip_beads_field_test.dart` | **Adapt** | Delete 6 golden captures; keep the rest. |
| `test/core/design_system/widgets/controls_test.dart` | **Adapt** | Delete 10 golden captures; keep the rest. |
| `test/core/design_system/widgets/eva_button_test.dart` | **Adapt** | Delete 6 golden captures; keep the rest. |
| `test/core/design_system/widgets/eva_controlled_field_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/eva_range_slider_test.dart` | **Adapt** | Delete 1 golden capture; keep the rest. |
| `test/core/design_system/widgets/eva_text_field_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/eva_toast_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/focus_ring_gate_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/focus_ring_resolver_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/four_pointed_star_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/glass_blur_budget_test.dart` | **Drop** | Counts blur sites in source. |
| `test/core/design_system/widgets/glass_surface_test.dart` | **Adapt** | Delete 3 golden captures; keep the rest. |
| `test/core/design_system/widgets/hue_swatch_test.dart` | **Adapt** | Delete 1 golden capture; keep the rest. |
| `test/core/design_system/widgets/keystroke_taker_check_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/leaderboard_row_tile_golden_test.dart` | **Drop** | One screenshot, nothing else. |
| `test/core/design_system/widgets/mirrored_controller_check_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/neural_scaffold_test.dart` | **Adapt** | Delete 2 golden captures; keep the rest. |
| `test/core/design_system/widgets/passage_drop_cap_test.dart` | **Adapt** | Delete 2 golden captures; keep the rest. |
| `test/core/design_system/widgets/preview_line_test.dart` | **Adapt** | Delete 1 golden capture; keep the rest. |
| `test/core/design_system/widgets/primitives_text_scale_test.dart` | **Drop** | Text-scale matrix over the primitives. |
| `test/core/design_system/widgets/progress_beads_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/seal_monogram_test.dart` | **Adapt** | Delete 1 golden capture; keep the rest. |
| `test/core/design_system/widgets/segmented_control_test.dart` | **Adapt** | Delete 3 golden captures; keep the rest. |
| `test/core/design_system/widgets/selection_model_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/design_system/widgets/settings_tile_test.dart` | **Adapt** | Delete 1 golden capture; keep the rest. |
| `test/core/design_system/widgets/streak_flame_test.dart` | **Adapt** | Delete 2 golden captures; keep the rest. |
| `test/core/design_system/widgets/sun_burst_test.dart` | **Adapt** | Delete 1 golden capture; keep the rest. |
| `test/core/design_system/widgets/surfaces_test.dart` | **Adapt** | Delete 6 golden captures; keep the rest. |
| `test/core/design_system/widgets/witness_sky_layout_test.dart` | **Drop** | `WitnessSky` is deleted. |
| `test/core/design_system/widgets/witness_sky_test.dart` | **Drop** | `WitnessSky` is deleted. |
| `test/core/diagnostics/frame_stats_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/diagnostics/frame_timing_recorder_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/arabic_digits_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/auth_session_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/drop_cap_text_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/quiz_session_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/reading_language_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/renderable_text_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/ritual_haptic_test.dart` | **Drop** | `RitualHaptic` is deleted. |
| `test/core/domain/entities/scripture_verse_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/selah_countdown_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/settings_enums_test.dart` | **Adapt** | Drop the sky enum cases. |
| `test/core/domain/entities/sky_entry_test.dart` | **Drop** | `SkyEntry` is deleted. |
| `test/core/domain/entities/streak_summary_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/submit_result_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/today_reading_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/user_role_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/entities/user_settings_test.dart` | **Adapt** | Drop the sky and haptic fields. |
| `test/core/domain/entities/vespers_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/domain/repositories/settings_repository_test.dart` | **Adapt** | Drop the haptic key. |
| `test/core/domain/repositories/sky_repository_test.dart` | **Drop** | `SkyRepository` is deleted. |
| `test/core/domain/usecase/usecase_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/navigation/app_routes_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/navigation/auth_status_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/navigation/landing_route_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/navigation/role_access_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/network/api_error_mapper_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/core/network/identity_headers_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/auth/data/fake_auth_repository_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/auth/domain/login_credentials_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/auth/domain/usecases/auth_usecases_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/auth/presentation/bloc/auth_bloc_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/auth/presentation/pages/login_accessibility_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/auth/presentation/pages/login_field_stability_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/auth/presentation/pages/login_geometry_test.dart` | **Drop** | Measures boxes against the deleted prototype. |
| `test/features/auth/presentation/pages/login_page_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/auth/presentation/pages/login_text_scale_test.dart` | **Drop** | Text-scale matrix over `/login`. |
| `test/features/auth/presentation/widgets/role_picker_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/dock/presentation/dock_ripple_paint_test.dart` | **Drop** | Ripple geometry read from the deleted prototype. |
| `test/features/dock/presentation/widgets/lumen_dock_test.dart` | **Adapt** | Drop the prototype assertions. |
| `test/features/home/data/datasources/library_catalogue_local_data_source_test.dart` | **Adapt** | Drop the prototype assertions. |
| `test/features/home/domain/greeting_period_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/home/domain/usecases/home_usecases_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/home/presentation/bloc/home_bloc_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/home/presentation/home_l10n_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/home/presentation/pages/home_accessibility_test.dart` | **Adapt** | Drop the selah semantics. |
| `test/features/home/presentation/pages/home_geometry_test.dart` | **Drop** | Measures boxes against the deleted prototype. |
| `test/features/home/presentation/pages/home_navigation_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/home/presentation/pages/home_page_test.dart` | **Adapt** | Drop the selah cases. |
| `test/features/home/presentation/pages/home_text_scale_test.dart` | **Drop** | Text-scale matrix over `/`. |
| `test/features/home/presentation/widgets/selah_boundary_test.dart` | **Drop** | `SelahCard` is deleted. |
| `test/features/home/presentation/widgets/selah_card_test.dart` | **Drop** | `SelahCard` is deleted. |
| `test/features/journey/domain/journey_rings_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/journey/domain/journey_usecases_test.dart` | **Adapt** | Drop the sky-count use case. |
| `test/features/journey/journey_contrast_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/journey/journey_geometry_test.dart` | **Drop** | Measures box sizes against constants. |
| `test/features/journey/journey_glyph_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/journey/journey_golden_test.dart` | **Drop** | Eleven screenshot groups, nothing else. |
| `test/features/journey/journey_harness.dart` | **Adapt** | Drop the sky repository. |
| `test/features/journey/journey_l10n_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/journey/journey_page_test.dart` | **Adapt** | Drop the sky-line cases. |
| `test/features/journey/journey_reentry_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/journey/journey_widgets_test.dart` | **Adapt** | Drop the sky-line cases. |
| `test/features/journey/medal_local_data_source_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/journey/medal_repository_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/data/cheer_repository_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/data/dio_leaderboard_repository_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/data/leaderboard_mapper_regex_reuse_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/data/leaderboard_mapper_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/data/stub_leaderboard_repository_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/domain/leaderboard_ranking_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/domain/leaderboard_usecases_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/presentation/communion_accessibility_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/presentation/communion_golden_test.dart` | **Drop** | Three screenshots, nothing else. |
| `test/features/leaderboard/presentation/communion_navigation_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/presentation/communion_page_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/presentation/leaderboard_cubit_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/leaderboard/presentation/leaderboard_overflow_test.dart` | **Adapt** | Harnesses move to `SettingsScope(adapter:)`. |
| `test/features/quiz/domain/answer_haptic_test.dart` | **Drop** | `AnswerHaptic` is deleted. |
| `test/features/quiz/domain/quiz_use_cases_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/bloc/quiz_bloc_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/pages/quiz_accessibility_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/pages/quiz_haptic_test.dart` | **Drop** | Quiz haptics are deleted. |
| `test/features/quiz/presentation/pages/quiz_page_test.dart` | **Adapt** | The quiz flow changed. |
| `test/features/quiz/presentation/pages/quiz_result_sheet_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/pages/quiz_text_scale_test.dart` | **Drop** | Text-scale matrix over `/quiz`. |
| `test/features/quiz/presentation/quiz_l10n_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/result_l10n_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/widgets/quiz_geometry_test.dart` | **Drop** | Measures boxes against the deleted prototype. |
| `test/features/quiz/presentation/widgets/quiz_option_card_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/widgets/result_sheet_accessibility_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/widgets/result_sheet_geometry_test.dart` | **Drop** | Measures box sizes against constants. |
| `test/features/quiz/presentation/widgets/result_sheet_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/quiz/presentation/widgets/result_sheet_text_scale_test.dart` | **Drop** | Text-scale matrix over the result sheet. |
| `test/features/reading/data/dio_repositories_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/data/mappers/scripture_mapper_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/data/mappers/streak_history_mapper_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/data/mappers/streak_summary_mapper_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/data/mappers/submit_result_mapper_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/data/mappers/today_reading_mapper_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/domain/breath_guide_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/domain/reading_focus_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/presentation/bloc/reading_cubit_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/presentation/pages/reading_accessibility_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/presentation/pages/reading_geometry_test.dart` | **Drop** | Measures boxes against the deleted prototype. |
| `test/features/reading/presentation/pages/reading_glyph_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/presentation/pages/reading_haptics_test.dart` | **Drop** | Reading haptics are deleted. |
| `test/features/reading/presentation/pages/reading_navigation_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/presentation/pages/reading_page_test.dart` | **Adapt** | Drop the sky scope. |
| `test/features/reading/presentation/pages/reading_ritual_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/reading/presentation/pages/reading_sky_preferences_test.dart` | **Drop** | Sky preferences are deleted. |
| `test/features/reading/presentation/pages/reading_text_scale_test.dart` | **Drop** | Text-scale matrix over `/reading`. |
| `test/features/reading/presentation/reading_l10n_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/data/mappers/servant_mappers_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/data/repositories/servant_repositories_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/data/servant_contract_payloads.dart` | **Keep** | Servant payload fixtures. |
| `test/features/servant/domain/entities/servant_entities_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/domain/repositories/servant_repositories_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/domain/usecases/servant_usecases_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/cubit/question_authoring_cubit_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/cubit/schedule_reading_cubit_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/cubit/servant_report_cubit_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/pages/question_authoring_page_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/pages/schedule_reading_page_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/pages/servant_home_page_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/pages/servant_report_page_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/servant_golden_test.dart` | **Drop** | Four screenshots, nothing else. |
| `test/features/servant/presentation/servant_harness.dart` | **Keep** | Shared servant harness. |
| `test/features/servant/presentation/servant_l10n_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/servant_text_scale_test.dart` | **Drop** | Text-scale matrix over `/servant`. |
| `test/features/servant/presentation/widgets/question_option_editor_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/servant/presentation/widgets/roster_row_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/settings/data/counting_shared_preferences.dart` | **Keep** | Counting preferences fake. |
| `test/features/settings/data/settings_local_data_source_test.dart` | **Adapt** | Drop the sky and haptic keys. |
| `test/features/settings/data/settings_single_writer_test.dart` | **Adapt** | Drop the haptic writer. |
| `test/features/settings/data/settings_write_diff_test.dart` | **Adapt** | Drop the haptic key. |
| `test/features/settings/domain/settings_clamps_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/settings/domain/usecases/settings_usecases_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/settings/presentation/cubit/settings_cubit_test.dart` | **Adapt** | Drop the sky and haptic states. |
| `test/features/settings/presentation/pages/settings_accessibility_test.dart` | **Adapt** | Drop the haptic semantics. |
| `test/features/settings/presentation/pages/settings_haptics_test.dart` | **Drop** | The haptics setting is deleted. |
| `test/features/settings/presentation/pages/settings_page_test.dart` | **Adapt** | Drop the sky and haptic rows. |
| `test/features/settings/presentation/pages/settings_text_scale_test.dart` | **Drop** | Text-scale matrix over `/settings`. |
| `test/features/settings/presentation/pages/workshop_page_test.dart` | **Adapt** | Drop the sky and haptic rows. |
| `test/features/settings/presentation/widgets/workshop_app_bar_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/settings/presentation/widgets/workshop_golden_test.dart` | **Drop** | One screenshot, nothing else. |
| `test/features/settings/presentation/widgets/workshop_restore_toast_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/settings/presentation/widgets/workshop_rows_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/settings/presentation/widgets/workshop_segment_row_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/settings/presentation/workshop_logic_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/features/sky/data/sky_local_data_source_test.dart` | **Drop** | Sky storage is deleted. |
| `test/features/sky/data/sky_repository_impl_test.dart` | **Drop** | The sky repository is deleted. |
| `test/features/sky/domain/sky_star_cap_test.dart` | **Drop** | The star cap is deleted. |
| `test/features/sky/presentation/cubit/sky_cubit_test.dart` | **Drop** | The sky cubit is deleted. |
| `test/flutter_test_config.dart` | **Keep** | Golden font hook. |
| `test/font_loading_test.dart` | **Keep** | The bundled fonts load. |
| `test/golden_pairs_test.dart` | **Drop** | Checks the PNG pairs on disk; the PNGs are gone. |
| `test/l10n/app_localizations_test.dart` | **Adapt** | Drop the haptic strings. |
| `test/l10n/l10n_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/layer_census_test.dart` | **Drop** | Counts layers per screen. |
| `test/painter_repaint_test.dart` | **Drop** | Counts painter repaints. |
| `test/rebuild_isolation_budget_test.dart` | **Keep** | Drop the `witness_sky.dart` import; re-measure the counts. |
| `test/setstate_budget_test.dart` | **Drop** | Scans for `setState` call sites. |
| `test/support/app_harness.dart` | **Keep** | Shared app harness. |
| `test/support/arabic_typography_gate.dart` | **Drop** | Fixture for the typography measurement. |
| `test/support/arabic_typography_gate_test.dart` | **Drop** | Tests the typography fixture itself. |
| `test/support/contract_payloads.dart` | **Keep** | Backend payload fixtures. |
| `test/support/css_reference.dart` | **Drop** | Parses the deleted `eva/redesign.html`. |
| `test/support/design_system_harness.dart` | **Keep** | Shared widget harness. |
| `test/support/fake_dio.dart` | **Keep** | Shared Dio fake. |
| `test/support/font_coverage.dart` | **Keep** | Font inventory. |
| `test/support/font_coverage_test.dart` | **Keep** | The font inventory matches `assets/fonts`. |
| `test/support/freezed_types.dart` | **Keep** | Freezed type inventory. |
| `test/support/home_harness.dart` | **Adapt** | Drop the selah fixture. |
| `test/support/layer_census.dart` | **Drop** | Fixture for the layer count. |
| `test/support/live_payloads.dart` | **Keep** | Live payload fixtures. |
| `test/support/login_harness.dart` | **Keep** | Shared login harness. |
| `test/support/lumen_cpu_mirror.dart` | **Keep** | Pure-Dart mirror of the shader. |
| `test/support/project_import_graph.dart` | **Keep** | Import-graph walker. |
| `test/support/quiz_harness.dart` | **Keep** | Shared quiz harness. |
| `test/support/reading_harness.dart` | **Keep** | Shared reading harness. |
| `test/support/rebuild_counter.dart` | **Keep** | Rebuild counter. |
| `test/support/settings_harness.dart` | **Adapt** | Drop the haptic key. |
| `test/support/ticker_census.dart` | **Drop** | Fixture for the ticker count. |
| `test/support/utf16.dart` | **Keep** | UTF-16 helper. |
| `test/text_theme_callsite_test.dart` | **Keep** | No dead imports; no API break found. |
| `test/ticker_census_test.dart` | **Drop** | Counts running tickers. |
| `test/viewport_matrix_test.dart` | **Drop** | Viewport matrix over every screen. |
