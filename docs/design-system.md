# Evangelion Design System

*Complete, self-contained reference for designing and implementing Evangelion interfaces. No prior project knowledge required.*

## Table of Contents

- [Overview](#overview)
- [Design Philosophy](#design-philosophy)
- [Dependencies](#dependencies)
- [Color System](#color-system)
- [Spacing](#spacing)
- [Border Radius](#border-radius)
- [Elevation](#elevation)
- [Typography](#typography)
- [Motion & Animation](#motion--animation)
- [Theme](#theme)
- [Layout Components](#layout-components)
- [Interactive Components](#interactive-components)
- [Form Components](#form-components)
- [Feedback & State Components](#feedback--state-components)
- [Display & Data Components](#display--data-components)
- [Decoration & Effects](#decoration--effects)
- [Focus & Accessibility](#focus--accessibility)
- [Performance Guidelines](#performance-guidelines)
- [Usage Patterns](#usage-patterns)
- [File Reference](#file-reference)

## Overview

The Evangelion design system is a **dark glassmorphic aesthetic** with luminous amber accents, optimized for bilingual (English/Arabic) content. It emphasizes depth through translucency, glows, and ambient effects rather than traditional elevation/shadows.

**Primary accent:** Amber/Ember (`#E8A33D` dark / `#D4891A` light)  
**Style:** Glassmorphic, luminous, contemplative  
**Directionality:** Full RTL/LTR support with Arabic typography

## Design Philosophy

- **Depth without elevation**: All `elevation = 0`. Depth is created via glass surfaces, borders, glows, and layered backgrounds
- **Luminous accents**: Ember/gold tones provide warmth and focus
- **Glassmorphism**: Translucent surfaces with subtle borders and ambient glows
- **Bilingual first**: Seamless switching between Latin (Inter/EBGaramond) and Arabic (Amiri/IBM Plex Sans Arabic) typography
- **Performance conscious**: Respects reduced motion, uses shader tiers, optimizes rendering
- **Accessible**: Keyboard navigable, semantic labels, focus indicators

## Dependencies

Required packages (from `pubspec.yaml`):

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_animate: ^4.5.0
  skeletonizer: ^1.4.3
  auto_route: ^10.0.1  # For tab routing only (EvaTabTickerGate)
```

**Fonts** (bundled in `assets/fonts/`):

- `EBGaramond` (400, 500, 600, 700, 800, RegularItalic 400)
- `Inter` (400, 500, 600, 700, 800)
- `IBMPlexSansArabic` (400, 500, 600)
- `Amiri` (400, 700, RegularItalic 400)
- `JetBrainsMono` (400, 600)

## Color System

All colors are accessed via `context.colors` where `EvaColors` extends `ThemeExtension<EvaColors>`.

### Core Colors

#### Dark Theme (Default)

| Name | Hex/Value | Purpose |
| --- | --- | --- |
| `canvas` | `#05081A` | Primary app background |
| `surface` | `#0D1224` | Cards, modals, sheets |
| `raised` | `#141A2E` | Elevated content areas, inputs |
| `ink` | `#EAE8F5` | Primary text |
| `ink2` | `#8A8FAD` | Secondary text, labels |
| `ink3` | `#424669` | Tertiary text, disabled states |
| `line` | `#1C2238` | Dividers, subtle borders |

#### Light Theme

| Name | Hex/Value | Purpose |
| --- | --- | --- |
| `canvas` | `#F0EEFF` | Primary app background |
| `surface` | `#FFFFFF` | Cards, modals, sheets |
| `raised` | `#E8E4FF` | Elevated content areas, inputs |
| `ink` | `#120E28` | Primary text |
| `ink2` | `#5A5480` | Secondary text, labels |
| `ink3` | `#9B97B8` | Tertiary text, disabled states |
| `line` | `#D5D0EF` | Dividers, subtle borders |

### Accent Colors

| Name | Dark | Light | Purpose |
| --- | --- | --- | --- |
| `ember` | `#E8A33D` | `#D4891A` | Primary action/accent |
| `emberDeep` | `#C77F1F` | `#B56C0C` | Pressed/active accent |
| `emberInk` | `#E8A33D` | `#845610` | Accent-colored text/icons |
| `onEmber` | `#0D0A04` | `#3A1E00` | Text on ember background |

### Status Colors

| Name | Dark | Light | Purpose |
| --- | --- | --- | --- |
| `ok` | `#4ECCA3` | `#1A8C6A` | Success |
| `okInk` | `#4ECCA3` | `#146C52` | Success text |
| `err` | `#FF6B6B` | `#D63B3B` | Error/danger |
| `errInk` | `#FF6B6B` | `#B72626` | Error text |

### Glass & Effects

| Name | Dark | Light | Purpose |
| --- | --- | --- | --- |
| `glassFill` | `Color(0x0DFFFFFF)` (5% white) | `Color(0x0A000000)` (4% black) | Glass surface fill |
| `glassBorder` | `Color(0x14FFFFFF)` (8% white) | `Color(0x14000000)` (8% black) | Glass border |
| `glassShadow` | `Color(0x59000000)` (35% black) | `Color(0x1F120E28)` (12% purple) | Glass shadow |
| `seam` | `Color(0xD9FFFFFF)` (85% white) | `Color(0xCC9A7B19)` (80% gold) | Decorative seam |
| `seamGlow` | `Color(0x99FFFFFF)` (60% white) | `Color(0x809A7B19)` (50% gold) | Seam glow |
| `bloom` | `Color(0x8CE457D6)` (magenta) | `Color(0x8CE457D6)` (magenta) | Decorative bloom |
| `emberSheen` | `Color(0x47FFFFFF)` (28% white) | `Color(0x47FFFFFF)` (28% white) | Sheen highlight |

### Effect Opacities

| Name | Dark | Light | Purpose |
| --- | --- | --- | --- |
| `orbOpacity` | `0.55` | `0.18` | Decorative orbs |
| `auroraOpacity` | `0.18` | `0.10` | Aurora/background effects |
| `bloomOpacity` | `1.0` | `0.55` | Bloom intensity |

### Sticker Palette

`StickerSlot` enum: `sky`, `lavender`, `pink`, `coral`, `teal`, `leaf`, `sun`

| Slot | Color | Usage |
| --- | --- | --- |
| `sky` | `#7CC4F0` | Decorative accent |
| `lavender` | `#B79CF0` | Decorative accent |
| `pink` | `#F58FC4` | Decorative accent |
| `coral` | `#F4836B` | Decorative accent |
| `teal` | `#4EC9BD` | Decorative accent |
| `leaf` | `#7FC96B` | Decorative accent |
| `sun` | `#F5C84C` | Decorative accent |

Access via `context.colors.sticker[StickerSlot.sky]` or `EvaStickerPalette.of(slot)`. `EvaColors` lerps sticker palette smoothly in theme transitions.

### Color Utilities

```dart
// Generate swatch from hue (HSL: s=70, l=62)
Color hueSwatchColor(int hue); // hue 0-360
int.get swatchColor; // extension
```

## Spacing

Base unit: **4pt grid**. All spacing is multiples of 4.

| Token | Value (px) | Use Case |
| --- | --- | --- |
| `EvaSpacing.base` | 4.0 | Grid base |
| `EvaSpacing.xs` | 4.0 | Tight spacing, icon gaps |
| `EvaSpacing.sm` | 8.0 | Small gaps between elements |
| `EvaSpacing.md` | 12.0 | Medium gaps |
| `EvaSpacing.lg` | 16.0 | Default padding, standard gaps |
| `EvaSpacing.xl` | 20.0 | Section padding, card padding |
| `EvaSpacing.xxl` | 24.0 | Large section gaps |
| `EvaSpacing.xxxl` | 32.0 | Major section spacing |
| `EvaSpacing.huge` | 40.0 | Hero spacing |
| `EvaSpacing.screenHorizontal` | 20.0 (`xl`) | Horizontal screen padding |
| `EvaSpacing.card` | 20.0 (`xl`) | Card internal padding |

## Border Radius

| Token | Value (px) | Use Case |
| --- | --- | --- |
| `EvaRadii.button` | 14.0 | Buttons, small controls |
| `EvaRadii.input` | 14.0 | Text fields, inputs |
| `EvaRadii.card` | 18.0 | Cards, list tiles |
| `EvaRadii.quizOption` | 18.0 | Quiz options |
| `EvaRadii.chip` | 999.0 | Pills, segmented controls, toasts (fully rounded) |
| `EvaRadii.heroPanel` | 24.0 | Hero panels, bottom sheets |
| `EvaRadii.glassForm` | 28.0 | Glass forms, dialogs, modals |

## Elevation

**All elevations are 0.** No Material elevation is used anywhere in the design system.

```dart
// All set to 0 in EvaTheme
EvaElevations.none, card, appBar, dialog, bottomSheet, 
floatingActionButton, snackBar // all = 0
```

Visual hierarchy is achieved through:

- Background color differences (canvas → surface → raised)
- Glass borders and fills
- Glows and shadows (custom, not elevation-based)
- Layering and opacity

## Typography

### Font Families

| Family | Weights | Styles | Usage |
| --- | --- | --- | --- |
| `EBGaramond` | 400, 500, 600, 700, 800 | Regular, Italic (400) | Display, headlines - elegant serif |
| `Amiri` | 400, 700 | Regular, Italic (400) | Arabic scripture text |
| `IBMPlexSansArabic` | 400, 500, 600 | Regular | Arabic UI text |
| `Inter` | 400, 500, 600, 700, 800 | Regular | Latin UI text (body, labels) |
| `JetBrainsMono` | 400, 600 | Regular | Monospace labels, caps, data |

### Text Theme Mapping

`EvaTypography.textTheme(EvaColors colors)` creates a Material `TextTheme`:

| Style | Font Family | Usage |
| --- | --- | --- |
| `displayLarge`, `displayMedium`, `displaySmall` | `EBGaramond` (serif) | Large display text |
| `headlineLarge`, `headlineMedium`, `headlineSmall` | `EBGaramond` (serif) | Section headings |
| `titleLarge`, `titleMedium`, `titleSmall` | `Inter` (UI) | Card titles, list items |
| `bodyLarge`, `bodyMedium`, `bodySmall` | `Inter` (UI) | Body text |
| `labelLarge`, `labelMedium`, `labelSmall` | `Inter` (UI) | Labels, buttons |

All use colors from `EvaColors` (displayColor/bodyColor applied to base).

### Typography Utilities

```dart
// Scripture styles
TextStyle scriptureLatin(EvaColors colors);   // bodyLarge, EBGaramond
TextStyle scriptureArabic(EvaColors colors);  // bodyLarge, Amiri

// Monospace caps
TextStyle monoCaps(EvaColors colors);         // labelMedium, JetBrainsMono
String monoCapsText(String text, TextDirection direction); 
// Uppercases in LTR, returns unchanged in RTL

// RTL/Arabic awareness
String arabicAwareFamily(TextDirection direction, String latin);
TextStyle arabicAware(TextStyle style, TextDirection direction);
// Applies Amiri font family when direction is RTL
```

### Font Scaling

```dart
// Get text scaler for font size step
TextScaler evaScalerFor(int step);
// step 1: 0.90x, step 2: 0.95x, step 3: 1.00x, step 4: 1.10x, step 5+: 1.22x

// Apply scaling
EvaTypeScale(
  step: fontSizeStep, // 1-5
  child: ...,
)
```

`EvaTypeScale` uses `MediaQuery.copyWith(textScaler: ...)`. Clamps step via `clampFontStep(step)`.

## Motion & Animation

### Durations

| Token | Duration | Use Case |
| --- | --- | --- |
| `EvaMotion.fast` | 150ms | Micro-interactions, hovers, toggles |
| `EvaMotion.base` | 200ms | Standard transitions |
| `EvaMotion.screen` | 250ms | Screen element transitions |
| `EvaMotion.dockFade` | 300ms | Dock fade animations |
| `EvaMotion.dockInk` | 250ms | Dock ink animations |
| `EvaMotion.dockBeam` | 450ms | Dock beam animations |
| `EvaMotion.dockRipple` | 2600ms | Dock ripple effect |
| `EvaMotion.routeTransition` | 400ms | Route/page transitions |
| `EvaMotion.tabTransition` | 400ms | Tab switches |
| `EvaMotion.skeletonShimmer` | 1600ms | Skeleton shimmer loop |
| `EvaMotion.fleck` | 2000ms | Gold fleck animations |
| `EvaMotion.achievementDuration` | 180ms | Achievement animation |
| `EvaMotion.achievementSettle` | 344ms | Achievement settle |
| `EvaMotion.achievementExit` | 220ms | Achievement exit |

### Curves

| Token | Curve | Use Case |
| --- | --- | --- |
| `EvaMotion.fastCurve` | `Curves.easeOut` | Quick interactions |
| `EvaMotion.baseCurve` | `Curves.easeOut` | Default |
| `EvaMotion.screenCurve` | `Curves.easeOutCubic` | Screen transitions |
| `EvaMotion.interactiveCurve` | `Curves.easeOutExpo` | Interactive elements, parallax |
| `EvaMotion.fleckCurve` | `Curves.easeOut` | Flecks |
| `EvaMotion.dockRippleCurve` | `Cubic(0, 0, 0.2, 1)` | Dock ripple |
| `EvaMotion.achievementCurve` | `Curves.easeOutBack` | Achievement (bouncy) |
| `EvaShake` | Custom | Error shake animation |

**Achievement spring:** `SpringDescription.withDurationAndBounce(duration: 180ms, bounce: 0.38)`  
**Damping ratio:** Calculated from spring parameters  
**Overshoots:** When damping ratio < 1.0

### Route Transitions

```dart
// Fade + slide up from bottom
EvaMotion.fadeSlide(context, animation, secondaryAnimation, child)
// Slide distance: 8px, curve: easeOutCubic

// Parallax gone-slide (for complex navigation)
EvaMotion.goneSlide(context, animation, secondaryAnimation, child)
// goneRightFraction: 0.38, goneLeftFraction: -0.28
// Scales: goneRightScale 0.98, goneLeftScale 0.96

// Tab swap animation
EvaMotion.tabSwap(context, child, animation)
// Slides up 10px, scales from 0.985
```

All transitions respect `MediaQuery.disableAnimationsOf(context)`.

### `EvaAnimate` Widget

Controlled animation wrapper using `flutter_animate`:

```dart
EvaAnimate(
  effects: [
    MotionMoment.screen.fadeIn(),
    MotionMoment.screen.slide(Offset(0, 20)),
  ],
  trigger: someValue, // Re-plays when changed
  child: ...,
)
```

- Plays once on mount (after first frame)
- Replays when `trigger` changes
- Respects reduced motion (jumps to end)
- Uses longest effect duration for controller

### `MotionMoment` Enum

Pre-configured animation presets:

| Moment | Duration | Curve | Methods |
| --- | --- | --- | --- |
| `routine` | 200ms | `easeOutExpo` | `fadeIn()`, `fadeOut()`, `slide()`, `move()`, `scale()` |
| `screen` | 250ms | `easeOutExpo` | Same as above |
| `achievement` | 344ms | `easeOutBack` | Same as above |
| `achievementExit` | 220ms | `easeOutBack` | Same as above |

### `EvaTabTickerGate`

Disables tickers when tab not active (critical for performance):

```dart
EvaTabTickerGate(
  tabIndex: 0,
  child: MyTabContent(),
)
```

Requires `TabsRouterScope` (from `auto_route`). Falls back to showing child if not in tab context.

## Theme

### Building Themes

```dart
// Dark theme
ThemeData darkTheme = EvaTheme.build(const EvaColors.dark());
// Light theme  
ThemeData lightTheme = EvaTheme.build(const EvaColors.light());

// Or use pre-built
ThemeData dark = EvaThemeDark.theme;
ThemeData light = EvaThemeLight.theme;
```

### Theme Configuration Details

`EvaTheme.build(EvaColors colors)` configures:

**Core:**

- `scaffoldBackgroundColor`, `canvasColor`: `colors.canvas`
- `cardColor`: `colors.surface`
- `dividerColor`: `colors.line`
- `disabledColor`: `colors.ink3`
- `focusColor`: `colors.ember.withValues(alpha: 0.40)`
- Text themes from `EvaTypography.textTheme(colors)`
- Icon theme: `colors.ink2`

**Component themes (all elevation 0):**

- `AppBarTheme`: surface background, no elevation
- `CardTheme`: surface, rounded 18px
- `DialogTheme`: surface, rounded 28px
- `BottomSheetTheme`: surface, top rounded 24px, modal elevation 0
- `SnackBarTheme`: raised background, rounded 18px
- `FloatingActionButtonTheme`: surface background
- All navigation/drawer/popup themes: elevation 0

**ColorScheme:** Derived from `EvaColors` with brightness detection from canvas color.

**Extensions:** `[colors]` added to theme extensions.

## Layout Components

### `NeuralScaffold`

Main app scaffold with ambient background and optional curtains/fades.

```dart
NeuralScaffold(
  child: ...,
  scrollable: false,           // Wrap in SingleChildScrollView if true
  padding: EdgeInsets.symmetric(horizontal: EvaSpacing.lg),
  overlay: Widget?,            // Positioned over content
  bottomFade: false,           // Show bottom gradient fade
  curtain: CurtainShape.bottom, // Fade direction
  tier: LumenShaderTier?,      // Override shader tier
)
```

**Behavior:**

- Uses transparent scaffold background if under `LumenBackdropScope`, else `colors.canvas`
- Applies system UI overlay style based on brightness
- Tracks pointer for neural motion effects
- Renders `LumenBackground` if not in backdrop scope
- Respects safe area
- Asserts: cannot pass `tier` when under `LumenBackdropScope`

**Curtain shapes:** `top`, `bottom`, `left`, `right` (from `package:evangelion/core/domain/entities/curtain_shape.dart`)

**Curtain gradients:**

- Dark: alphas `[0, 0.30, 0.80, 0.92]`, stops `[0, 0.22, 0.46, 1]`
- Light: alphas `[0, 0.35, 0.82, 0.94]`
- Side curtains: alpha 0.88 (dark) / 0.9 (light)

### `GlassSurface`

Glassmorphic container with optional interactivity.

```dart
GlassSurface(
  child: ...,
  radius: EvaRadii.card,           // 18.0 default
  padding: EdgeInsets.all(EvaSpacing.card), // 20.0 default
  border: true,                   // Show border
  fill: Color?,                   // Custom fill (not commonly used)
  borderColor: Color?,
  seam: true,                     // Decorative seam
  seamAlignment: Alignment?,
  seamWidthFactor: double?,
  seamTint: Color?,
  onTap: VoidCallback?,           // Makes it tappable
  semanticLabel: String?,         // Required if onTap != null
  bloomColor: Color?,
)
```

**Behavior:**

- Transparent background, border if enabled
- If `onTap` provided: requires `semanticLabel` (asserted), wrapped in `Semantics(button: true)`, `EvaFocusRing`, `EvaInk`
- Decorative seam overlay (when `seam: true`)

**Constants:**

```dart
kGlassBloomFadeStop = 0.68
kGlassBloomRadius = 1.0
kGlassBloomCenter = Alignment(0, 1)
kGlassSeamWidthFactor = 0.72
kGlassSeamHeight = 2
kGlassSeamCornerRadius = 2
kGlassSeamAlignment = Alignment(0, 0.6)
kGlassSeamGlowBlur = 14
kGlassBlurSigma = 24
```

### `HairlineDivider`

Thin divider line.

```dart
HairlineDivider() // Uses colors.line
```

## Interactive Components

### `EvaButton`

Primary button with variants, animations, focus management.

```dart
EvaButton(
  label: 'Continue',
  labelFamily: EvaTypography.uiFamily, // Required
  onPressed: () {},              // null = disabled
  variant: EvaButtonVariant.primary, // primary | secondary | ghost
  icon: Icons.arrow_forward,     // Optional leading icon
  trailingChevron: false,        // Show trailing chevron
  expanded: true,                // Full width (default) or wrap content
  height: 52,                    // kEvaButtonHeight default
  semanticLabel: String?,        // Defaults to label
)
```

**Variants:**

| Variant | Background | Foreground | Border | Glow | Use Case |
| --- | --- | --- | --- | --- | --- |
| `primary` | `colors.ember` | `colors.onEmber` | None | Ember glow (shadow) | Primary actions |
| `secondary` | Transparent | `colors.emberInk` | Ember ink border (alpha 0.55) | None | Secondary actions |
| `ghost` | Transparent | `colors.ink2` (hover: `emberInk`) | Glass border | None | Tertiary/subtle actions |

**States:**

- Hover: changes background/foreground/border per variant
- Press: scales to 0.98, pressed background/glow
- Disabled: `onPressed == null`, opacity 0.45
- Focus: shows focus ring via `EvaFocusRing`

**Constants:**

```dart
kEvaButtonRadius = EvaRadii.chip (999)
kEvaButtonGoldRimAlpha = 0.55
kEvaButtonHeight = 52
kEvaButtonDisabledOpacity = 0.45
kEvaButtonChevronSize = 16
kEvaButtonRipplePeriod = Duration(milliseconds: 2400)
```

**Ripple effect:** Primary buttons get animated ripple (neural motion scope integration).

### `IconActionButton`

Icon-based action button.

```dart
IconActionButton(
  icon: Icons.settings,
  onPressed: () {},
  semanticLabel: 'Settings',
)
```

### `TextLink`

Styled text link.

```dart
TextLink(
  text: 'Learn more',
  onTap: () {},
)
```

### `EvaToggle`

Toggle switch with animated knob.

```dart
EvaToggle(
  value: true,
  onChanged: (bool value) {},
  labels: EvaToggleLabels(on: 'On', off: 'Off'),
)
```

**Specs:**

- Track: 38x20px, radius 10px
- Tap target: 44x24px (accessible)
- Knob: 16x16px circle, travels 18px
- Knob color: `#FFFFFF` (white)
- On state: track has ember tint (alpha 0.3) with glow
- Animation: 250ms, curve `Cubic(0.34, 1.56, 0.64, 1)` (bouncy)
- Semantics: toggled state, label from labels

### `SegmentedControl<T>`

Segmented selector with keyboard navigation.

```dart
SegmentedControl<String>(
  values: ['Day', 'Week', 'Month'],
  selected: selectedValue,
  labelOf: (value) => value,
  onChanged: (value) {},
  labelFamilyOf: (value) => EvaTypography.uiFamily, // Optional
  semanticLabel: 'Time range',
  wide: false, // Wide layout mode
)
```

**Features:**

- Animated thumb sliding between segments (350ms)
- Keyboard navigation: Arrow keys (RTL-aware)
- Home/End keys jump to first/last
- Focus ring on track
- `wide: true` mode for larger labels

**Specs:**

- Track radius: `EvaRadii.chip` (999)
- Track padding: 3px
- Segment padding: horizontal 12px, vertical 8px (normal), vertical 12px (wide)
- Thumb has glow and sheen effects
- Minimum segment width: 44px

**Utilities:**

```dart
T? nextSelection<T>({required List<T> values, required T selected, required int step});
int selectionStepFor({required TextDirection direction, required bool logicalKeyForward});
```

## Form Components

### `EvaTextField`

Styled text input with label and validation.

```dart
EvaTextField(
  label: 'Email',
  controller: _controller,
  hintText: 'Enter email',
  errorText: error,        // Shows error state if non-empty
  obscureText: false,
  keyboardType: TextInputType.emailAddress,
  textInputAction: TextInputAction.next,
  onSubmitted: (value) {},
  trailing: IconButton(...), // Optional trailing widget
  showLabel: true,
)
```

**Specs:**

- Height: 52px
- Radius: `EvaRadii.input` (14)
- Label: Uppercase, `monoCaps` style, `ink2` color
- Focus: Ember glow ring (spread 3px, alpha 0.12)
- Error: `err` border color
- Disabled: Reduced opacity fill
- Padding: left 16px, right 44px

**Focus behavior:**

- Focused + enabled: Shows focus ring border + glow
- Error + enabled: Shows error border
- Disabled: Different fill color

### `EvaControlledField`

Wrapper for controlled form fields (integration with form state management).

### `EvaRangeSlider`

Styled range slider.

```dart
EvaRangeSlider(
  value: _value,
  onChanged: (value) {},
  min: 0,
  max: 100,
)
```

### `FontSizeStepper`

Font size control stepper.

```dart
FontSizeStepper(
  step: currentStep, // 1-5
  onChanged: (step) {},
)
```

## Feedback & State Components

### `StateView`

Versatile state display for empty, error, or quiet states.

```dart
StateView(
  tone: StateViewTone.quiet, // quiet | failure
  icon: Icons.inbox_outlined,
  message: 'No items yet',
  title: 'Empty',           // Optional
  action: EvaButton(...),   // Optional
  compact: false,           // Compact inline mode
)
```

**Modes:**

- **Full mode** (default): Centered, large emblem (136px), rule divider, optional title
- **Compact mode**: Horizontal layout, smaller emblem (64px), title inline

**Tones:**

- `quiet`: Uses `ink2`/`ink` colors
- `failure`: Uses `err` colors for emphasis

**Animation:** Emblem animates on appear (rotate -4.6 degrees, scale from 0.92)

**Specs:**

- Emblem size: 136px (full), 64px (compact)
- Icon size: ~68px (full)
- Message max width: 420px (full)
- Compact gap: 16px

### `ErrorView`

Specialized error display with retry action.

```dart
ErrorView(
  message: 'Something went wrong',
  onRetry: () {},
  retryLabel: 'Retry',           // Required if onRetry provided
  retryFamily: EvaTypography.uiFamily, // Required if onRetry provided
)
```

**Assertions (debug):**

- If `onRetry != null`, must provide `retryLabel`
- If `onRetry != null`, must provide `retryFamily`

**Features:**

- Restart icon in `err` color
- Live region semantics
- Retry button as secondary variant
- Scrollable for small screens

### `EmptyState`

Empty state with icon, title, message.

```dart
EmptyState(
  icon: Icons.book_outlined,
  title: 'No Readings',
  message: 'Check back tomorrow for new readings.',
  action: EvaButton(...), // Optional
)
```

**Specs:**

- Icon box: 80px, icon size: 48px
- Icon color: `ink2`
- Title uses `headlineMedium` style
- Message uses `bodyMedium` in `ink2`
- Stack gap: 16px
- Padding: 20px all sides

### `EvaToast`

Toast notification.

```dart
EvaToast(
  message: 'Saved successfully',
  leading: Icon(Icons.check, color: colors.ok), // Optional
  fontFamilyFallback: [...], // Optional
)
```

**Specs:**

- Padding: horizontal 18px, vertical 10px
- Border radius: 99px (pill)
- Background: `colors.surface.withValues(alpha: 0.9)`
- Border: `colors.ember.withValues(alpha: 0.5)`
- Shadow: soft drop shadow
- Text: `monoCaps` style, small caps
- Live region semantics
- Centered on screen

### Skeleton Loading

#### `EvaSkeleton`

Skeleton wrapper with shimmer effect.

```dart
// Bones mode (zone skeleton)
EvaSkeleton(
  label: 'Loading content',
  child: Column(
    children: [
      EvaBoneLine(width: double.infinity),
      EvaBoneBlock(height: 100),
    ],
  ),
)

// Content mode
EvaSkeleton.content(
  label: 'Loading profile',
  child: ProfileContent(),
)
```

**Behavior:**

- Uses `skeletonizer` package
- Shimmer effect with base `colors.raised`, highlight `lerp(base, ink, 0.18)`
- Respects reduced motion (solid color)
- Bones mode uses `Skeletonizer.zone`, content mode uses `Skeletonizer`
- Excludes semantics from children, provides label on container

#### Skeleton primitives

```dart
EvaBoneLine(
  width: 200,           // null = fill
  height: 13,           // default
  radius: EvaRadii.chip,
)

EvaBoneBlock(
  width: 100,
  height: 80,
  radius: EvaRadii.card,
)

EvaBoneCircle(
  size: 40,
)
```

All use `Bone` from `skeletonizer`.

## Display & Data Components

### `EvaSectionHeader`

Section header component.

```dart
EvaSectionHeader(
  title: 'Today\'s Reading',
)
```

### `StatTile`

Statistic display tile.

```dart
StatTile(
  label: 'Streak',
  value: '7',
  icon: Icons.local_fire_department,
)
```

### `ProgressBeads`

Progress indicator with beads.

```dart
ProgressBeads(
  total: 5,
  completed: 3,
)
```

### `PassageDropCap`

Drop cap for scripture passages.

```dart
PassageDropCap(
  text: 'In the beginning...',
)
```

### `SealMonogram`

Decorative seal/monogram.

```dart
SealMonogram(
  letter: 'E',
)
```

### `StreakFlame`

Streak flame indicator.

```dart
StreakFlame(
  active: true,
)
```

### `LeaderboardRowTile`

Complex leaderboard row with animations and interactions.

```dart
LeaderboardRowTile(
  row: leaderboardRow,
  isReader: false,
  displayPosition: 3,
  metric: LeaderboardMetric.light, // light | streaks
  isVeiled: false,
  isCheered: false,
  entranceIndex: 0,      // For staggered entrance animation
  onCheer: () {},
)
```

**Features:**

- Staggered entrance animation (80ms base + 45ms per index, 300ms duration)
- Reader highlighting (ember left/right border)
- Veiled names for non-readers
- Cheer orb
- Metric switching (light/score vs streaks)
- RTL-aware

**Specs:**

- Rank width: 24px
- Mark size: 30px

### `PreviewLine`

Preview/truncated text line.

```dart
PreviewLine(
  text: 'Preview content...',
)
```

### Decoration Widgets

```dart
FourPointedStar(size: 24, color: colors.ember)
SunBurst(size: 48)
```

## Decoration & Effects

### Lumen Background System

Shader-based ambient background with performance tiers.

**Components:**

- `LumenBackground` - Main background widget
- `LumenBackdrop` / `LumenBackdropScope` - App-wide scope
- `LumenScene` - Scene state/parameters
- `LumenCanvas` - Shader canvas painter
- `LumenProgram` - Shader program loading
- `LumenPreferences` / `LumenPreferencesScope` - User preferences
- `LumenShaderTier` / `LumenTiers` - Performance tiers
- `LumenUniforms` - Shader uniforms

**Shader tiers** (auto-selected based on device/capabilities):

- `full` - All effects enabled
- `reduced` - Reduced effects
- `off` - Solid color only

**Behavior:**

- Loads shaders asynchronously
- In light mode, applies color multiply filter
- Respects `LumenPreferences.enabled`
- Pointer tracking via `NeuralMotionScope`
- Uses `RepaintBoundary`
- Can be overridden with `tier` parameter on `NeuralScaffold` (but not under `LumenBackdropScope`)

### Other Effects

```dart
// Gold flecks
GoldFlecks()

// Neural motion (pointer tracking)
NeuralMotionScope
// Access: NeuralMotionScope.of(context).lumenScene.pointer.value

// Ritual haptics
RitualHaptics

// Ambient tick budget (performance)
AmbientTickBudget
```

## Focus & Accessibility

### Focus System

**`EvaFocusRing`** wraps interactive elements with focus indication:

```dart
EvaFocusRing(
  child: ...,
  idleBorder: Border?, // Border when not focused
  radius: EvaRadii.button,
  enabled: true,
  onKeyEvent: KeyEventResult Function(FocusNode, KeyEvent)?,
)
```

- Shows ember border (width 2, alpha 0.40) when focused
- Manages focus node
- Provides `EvaFocusRingScope`

**`EvaInk`** provides ink splash and focus integration:

```dart
EvaInk(
  onPressed: () {},
  child: ...,
  borderRadius: BorderRadius.circular(...),
  onHighlightChanged: (pressed) {},
)
```

- Must be descendant of `EvaFocusRing`
- Integrates with focus node from scope
- Assertions enforce proper usage

**`EvaFocusRingScope`** - Inherited widget providing focus node to descendants.

### Accessibility Requirements

**Must follow:**

- Tappable `GlassSurface` requires `semanticLabel`
- `ErrorView` with retry requires `retryLabel` and `retryFamily`
- `EvaButton` uses `Semantics(button: true, enabled: ...)`, excludes semantics on label
- `EvaToggle` has toggled semantics
- `EvaToast` uses `Semantics(liveRegion: true)`
- `StateView`, `ErrorView` use live regions for errors
- `EvaSkeleton` provides labels, excludes children semantics
- All animations respect `MediaQuery.disableAnimationsOf(context)`
- Keyboard navigation supported where appropriate (SegmentedControl)

### Utilities

```dart
// Focus ring border
Border evaFocusRingBorder(EvaColors colors);
// Returns: Border.all(color: ember.withValues(alpha: 0.40), width: 2)

// Focus ring spec
EvaFocusRingSpec evaFocusRingSpec(EvaColors colors);
// width: 2, color: ember.withValues(alpha: 0.40)
```

## Performance Guidelines

### Critical Rules

1. **Elevation is always 0** - Don't add elevation, use glass/glow
2. **Respect reduced motion** - Check `MediaQuery.disableAnimationsOf(context)`, provide fallbacks
3. **Use shader tiers** - Let `LumenTiers` auto-select, avoid forcing `tier` unless necessary
4. **Ticker optimization** - Use `EvaTabTickerGate` for tab content
5. **Repaint boundaries** - Use `RepaintBoundary` for complex/animated widgets
6. **Pointer tracking** - Only active where needed (NeuralScaffold handles it)

### Best Practices

- Use `AnimatedContainer` with `Duration.zero` when animations disabled
- Use `kAlwaysCompleteAnimation` / `kAlwaysDismissedAnimation` when animations disabled
- Avoid rebuilding expensive widgets; use const constructors where possible
- Glass effects can be expensive - use sparingly
- Skeleton loading for async content
- Test with reduced motion enabled

### Animation Disabling Pattern

```dart
final bool animate = !MediaQuery.disableAnimationsOf(context);
// Use animate ? duration : Duration.zero
```

## Usage Patterns

### Screen Template

```dart
import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/material.dart';

class MyScreen extends StatelessWidget {
  const MyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    
    return NeuralScaffold(
      scrollable: true,
      padding: EdgeInsets.symmetric(horizontal: EvaSpacing.screenHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: EvaSpacing.xl),
          EvaSectionHeader(title: l10n.sectionTitle),
          SizedBox(height: EvaSpacing.lg),
          GlassSurface(
            child: Column(
              children: [
                // Content
              ],
            ),
          ),
          SizedBox(height: EvaSpacing.xxl),
        ],
      ),
    );
  }
}
```

### Form Pattern

```dart
Column(
  children: [
    EvaTextField(
      label: l10n.email,
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      errorText: _emailError,
    ),
    SizedBox(height: EvaSpacing.lg),
    EvaButton(
      label: l10n.submit,
      labelFamily: EvaTypography.uiFamily,
      onPressed: _canSubmit ? _submit : null,
    ),
  ],
)
```

### Settings Pattern

```dart
SettingsGroup(
  children: [
    SettingsTile(
      title: l10n.darkMode,
      trailing: EvaToggle(
        value: isDark,
        onChanged: _toggleTheme,
        labels: EvaToggleLabels(on: l10n.on, off: l10n.off),
      ),
    ),
    SettingsTile(
      title: l10n.language,
      trailing: SegmentedControl(
        values: ['en', 'ar'],
        selected: locale,
        labelOf: (v) => v.toUpperCase(),
        onChanged: _changeLocale,
      ),
      onTap: null, // or provide for navigation
    ),
  ],
)
```

### Loading State

```dart
EvaSkeleton(
  label: l10n.loading,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      EvaBoneLine(width: 200, height: 24),
      SizedBox(height: EvaSpacing.md),
      EvaBoneBlock(height: 120, width: double.infinity),
      SizedBox(height: EvaSpacing.sm),
      EvaBoneLine(width: double.infinity),
      SizedBox(height: EvaSpacing.sm),
      EvaBoneLine(width: 150),
    ],
  ),
)
```

### Error State

```dart
ErrorView(
  message: l10n.errorMessage,
  onRetry: _retry,
  retryLabel: l10n.retry,
  retryFamily: EvaTypography.uiFamily,
)
```

### RTL/Arabic Text

```dart
Text(
  arabicText,
  style: arabicAware(
    Theme.of(context).textTheme.bodyLarge!,
    Directionality.of(context),
  ),
)

// Or use scripture style
Text(
  verse,
  style: isArabic 
    ? scriptureArabic(context.colors)
    : scriptureLatin(context.colors),
)
```

### Animation

```dart
EvaAnimate(
  effects: [
    MotionMoment.screen.fadeIn(begin: 0),
    MotionMoment.screen.slide(Offset(0, 16)),
  ],
  child: Card(),
)
```

## File Reference

### Tokens

- `lib/core/design_system/tokens/eva_colors.dart` - Color palette
- `lib/core/design_system/tokens/eva_spacing.dart` - Spacing scale
- `lib/core/design_system/tokens/eva_radii.dart` - Border radius
- `lib/core/design_system/tokens/eva_elevations.dart` - Elevations (all 0)
- `lib/core/design_system/tokens/eva_motion.dart` - Durations, curves, transitions
- `lib/core/design_system/tokens/eva_typography.dart` - Typography system
- `lib/core/design_system/tokens/eva_type_scale.dart` - Font scaling widget
- `lib/core/design_system/tokens/eva_hue.dart` - Hue utilities
- `lib/core/design_system/tokens/sticker_palette.dart` - Sticker colors

### Theme

- `lib/core/design_system/theme/eva_theme.dart` - Theme builder
- `lib/core/design_system/theme/eva_theme_dark.dart` - Dark theme
- `lib/core/design_system/theme/eva_theme_light.dart` - Light theme

### Motion

- `lib/core/design_system/motion/eva_animate.dart` - Animation utilities

### Effects

- `lib/core/design_system/effects/lumen_background.dart` - Main background
- `lib/core/design_system/effects/lumen_canvas.dart` - Shader canvas
- `lib/core/design_system/effects/lumen_scene.dart` - Scene management
- `lib/core/design_system/effects/lumen_program.dart` - Shader loading
- `lib/core/design_system/effects/lumen_preferences.dart` - Preferences
- `lib/core/design_system/effects/lumen_tier.dart` - Shader tiers
- `lib/core/design_system/effects/lumen_uniforms.dart` - Uniforms
- `lib/core/design_system/effects/neural_motion.dart` - Pointer tracking
- `lib/core/design_system/effects/gold_flecks.dart` - Flecks
- `lib/core/design_system/effects/ritual_haptics.dart` - Haptics
- `lib/core/design_system/effects/ambient_tick_budget.dart` - Performance

### Widgets (27+)

All in `lib/core/design_system/widgets/`: `glass_surface.dart`, `eva_button.dart`, `eva_text_field.dart`, `eva_toggle.dart`, `segmented_control.dart`, `neural_scaffold.dart`, `eva_toast.dart`, `error_view.dart`, `empty_state.dart`, `state_view.dart`, `skeleton.dart`, `settings_tile.dart`, `settings_group.dart`, `eva_section_header.dart`, `stat_tile.dart`, `progress_beads.dart`, `passage_drop_cap.dart`, `seal_monogram.dart`, `four_pointed_star.dart`, `sun_burst.dart`, `streak_flame.dart`, `leaderboard_row_tile.dart`, `focus_ring.dart`, `icon_action_button.dart`, `text_link.dart`, `eva_range_slider.dart`, `eva_controlled_field.dart`, `eva_tab_ticker_gate.dart`, `font_size_stepper.dart`, `hue_swatch.dart`, `preview_line.dart`, `hairline_divider.dart`

### Barrel Export

`lib/core/design_system/barrel.dart` - Exports all components

**Import everything:** `import 'package:evangelion/core/design_system/barrel.dart';`
