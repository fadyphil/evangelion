import 'package:evangelion/core/design_system/tokens/eva_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The Eva type system — five families mapped onto Material's `TextTheme`, plus
/// the scripture styles Material has no slot for and the Settings font-size
/// scaler.
///
/// `docs/plans/03-design-system.md` §5.2:
///
/// | Role | Family | Source |
/// | --- | --- | --- |
/// | `display` | EB Garamond 400/500/600/700/800 + italic | `F.display` |
/// | `scripture` | EB Garamond 400/500/600/700/800 + italic | `F.scripture` |
/// | `arabic` | Amiri 400/700 + italic — **scripture only** | `F.arabic` |
/// | `ui` | Inter 400/500/600/700/800 | `F.ui` |
/// | `uiArabic` | IBM Plex Sans Arabic 400/500/600 — **chrome** | `F.uiArabic` |
/// | `mono` | JetBrains Mono 400/600 | `F.mono` |
///
/// Six roles over **five** families. `display` and `scripture` share EB Garamond
/// because `eva/redesign.html` names one serif (`--scr`) for both. The previous
/// system had a separate display face, Cormorant Garamond, and retired it.
///
/// ## NO `google_fonts`
///
/// §5.2 says "Wire via `google_fonts` … with fonts bundled at build time so
/// first paint is not blocked on a network fetch." The second half is the
/// requirement and it is already met: the twenty `.ttf` files under
/// `assets/fonts/` are declared in `pubspec.yaml` as five asset families, so a
/// `TextStyle(fontFamily: …)` resolves them offline. Adding `google_fonts` on top
/// would reintroduce the HTTP fetch `09-quality-gates.md` §11 names as the cause
/// of flaky goldens, and this phase may not add dependencies. So the families
/// are named directly and the `google_fonts` sentence is treated as superseded by
/// the bundling that followed it.
///
/// ## WHICH SLOTS GET WHICH FAMILY
///
/// §5.2 gives five *roles*, not fifteen slot assignments. The mapping used here
/// is the only reading consistent with the roles' names and with Material's
/// scale, and it is recorded here so it can be reviewed:
///
/// - `display{Large,Medium,Small}` and `headline{Large,Medium,Small}` → the
///   display serif. These are the slots the prototype's `F.display` occupied:
///   page titles, section headers, the greeting.
/// - `title*`, `body*` and `label*` → the UI sans, the slots `F.ui` occupied.
/// - `mono`, `scripture` and `arabic` have no slot at all — see [monoCaps],
///   [scriptureLatin] and [scriptureArabic].
///
/// ## SIZES ARE NOT INVENTED HERE
///
/// §5.2 specifies no font size, weight or line height. So the geometry comes
/// unchanged from the SDK's own Material 3 type scale
/// (`Typography.material2021().englishLike` — the same source `ThemeData` reads
/// when it localises a theme), and this file's job is exactly the decision §5.2
/// *does* make: which family renders each slot, and in which ink. A token table
/// that also restated the sizes would be a second copy of the framework's scale,
/// free to drift from it.
///
/// [englishLike] specifically, not `.white`/`.black`: those carry colour only
/// (`ThemeData.localize` layers the geometry over them at runtime), so reading a
/// size off them yields `null` — which is how this file's first draft produced a
/// `TextStyle` with no size at all.
///
/// The platform is left at `Typography.material2021()`'s own default rather than
/// `defaultTargetPlatform`. That is deliberate: the per-platform variants differ
/// only in their `fontFamilyFallback` lists, which this file replaces wholesale,
/// and pinning it keeps a golden captured on one host byte-identical on another.
abstract final class EvaTypography {
  /// `EB Garamond` — display AND latin scripture. `pubspec.yaml` family
  /// `EBGaramond`.
  ///
  /// **These were two families and are now one.** The redesign's type system
  /// names five slots and `--scr` ('EB Garamond') fills both the display role
  /// and the scripture role: `.jname` at 22px, the 64px streak numeral and
  /// `.bcard .bn` at 19px are all `--scr` at different weights. There is no
  /// separate display face in it, so `displayFamily` collapses onto
  /// [scriptureFamily] rather than naming a family the design does not have.
  ///
  /// Cormorant Garamond was the previous display face and is retired. The
  /// collapse is a design change, not a rename, and it is why this constant
  /// still exists as an alias: 5 call sites read it and none of them should
  /// have to change to follow the redesign.
  static const String displayFamily = 'EBGaramond';

  /// `EB Garamond` — latin scripture. `pubspec.yaml` family `EBGaramond`.
  static const String scriptureFamily = 'EBGaramond';

  /// `Amiri` — arabic SCRIPTURE only. `pubspec.yaml` family `Amiri`.
  static const String arabicFamily = 'Amiri';

  /// `IBM Plex Sans Arabic` — arabic UI chrome. `pubspec.yaml` family
  /// `IBMPlexSansArabic`, without the spaces.
  ///
  /// **This is the slot the redesign adds.** The previous system used one
  /// Arabic family for everything; `eva/redesign.html` uses `--ar` ('Amiri') for
  /// scripture and `--ui-ar` ('IBM Plex Sans Arabic') for chrome. Amiri is a
  /// naskh face and at 11-13px with a UI's letter-spacing it reads as a
  /// rendering of a label rather than as a label.
  ///
  /// **Declared here and wired in `arabicAware`, not at these call sites.**
  /// `arabicAware(style, direction)` takes the ambient direction and swaps the
  /// family, which is what [recorded decision 74][1] settled: a chrome label has
  /// no payload behind it, so there is no arm for a caller to pass.
  ///
  /// [1]: docs/agents/AGENT_CONTEXT.md decision 74, `feat/arabic-ui-family`.
  static const String uiArabicFamily = 'IBMPlexSansArabic';

  /// `Inter` — UI text. `pubspec.yaml` family `Inter`.
  static const String uiFamily = 'Inter';

  /// `JetBrains Mono` — mono-caps labels. `pubspec.yaml` family
  /// `JetBrainsMono`, without the space.
  static const String monoFamily = 'JetBrainsMono';

  static final TextTheme _geometry = Typography.material2021().englishLike;

  static TextTheme textTheme(EvaColors colors) {
    final TextTheme base = _geometry.apply(
      displayColor: colors.ink,
      bodyColor: colors.ink,
    );

    TextStyle? serif(TextStyle? style) =>
        style?.copyWith(fontFamily: displayFamily);
    TextStyle? ui(TextStyle? style) => style?.copyWith(fontFamily: uiFamily);

    return base.copyWith(
      displayLarge: serif(base.displayLarge),
      displayMedium: serif(base.displayMedium),
      displaySmall: serif(base.displaySmall),
      headlineLarge: serif(base.headlineLarge),
      headlineMedium: serif(base.headlineMedium),
      headlineSmall: serif(base.headlineSmall),

      titleLarge: ui(base.titleLarge),
      titleMedium: ui(base.titleMedium),
      titleSmall: ui(base.titleSmall),
      bodyLarge: ui(base.bodyLarge),
      bodyMedium: ui(base.bodyMedium),
      bodySmall: ui(base.bodySmall),
      labelLarge: ui(base.labelLarge),
      labelMedium: ui(base.labelMedium),
      labelSmall: ui(base.labelSmall),
    );
  }

  static TextStyle scriptureLatin(EvaColors colors) =>
      textTheme(colors).bodyLarge!.copyWith(fontFamily: scriptureFamily);

  static TextStyle scriptureArabic(EvaColors colors) =>
      textTheme(colors).bodyLarge!.copyWith(fontFamily: arabicFamily);

  static TextStyle monoCaps(EvaColors colors) =>
      textTheme(colors).labelMedium!.copyWith(fontFamily: monoFamily);
}

String monoCapsText(String text, TextDirection direction) =>
    direction == TextDirection.ltr ? text.toUpperCase() : text;

String arabicAwareFamily(TextDirection direction, String latin) =>
    direction == TextDirection.rtl ? EvaTypography.arabicFamily : latin;

TextStyle arabicAware(TextStyle style, TextDirection direction) =>
    direction == TextDirection.rtl
    ? style.copyWith(fontFamily: EvaTypography.arabicFamily)
    : style;

TextScaler evaScalerFor(int step) => switch (step) {
  1 => const TextScaler.linear(0.90),
  2 => const TextScaler.linear(0.95),
  3 => const TextScaler.linear(1.00),
  4 => const TextScaler.linear(1.10),
  _ => const TextScaler.linear(1.22),
};
