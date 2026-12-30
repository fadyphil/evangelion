import 'package:evangelion/core/design_system/tokens/sticker_palette.dart';
import 'package:material_ui/material_ui.dart';

@immutable
class EvaColors extends ThemeExtension<EvaColors> {
  const EvaColors({
    required this.canvas,
    required this.surface,
    required this.raised,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.emberInk,
    required this.okInk,
    required this.errInk,
    required this.line,
    required this.ember,
    required this.emberDeep,
    required this.onEmber,
    required this.ok,
    required this.err,
    required this.orbOpacity,
    required this.auroraOpacity,
    required this.glassFill,
    required this.glassBorder,
    required this.glassShadow,
    required this.seam,
    required this.seamGlow,
    required this.bloom,
    required this.bloomOpacity,
    required this.emberSheen,
    required this.sticker,
  });

  const EvaColors.dark()
    : canvas = const Color(0xFF05081A),
      surface = const Color(0xFF0D1224),
      raised = const Color(0xFF141A2E),
      ink = const Color(0xFFEAE8F5),
      ink2 = const Color(0xFF8A8FAD),
      ink3 = const Color(0xFF424669),
      line = const Color(0xFF1C2238),
      ember = const Color(0xFFE8A33D),

      emberInk = const Color(0xFFE8A33D),
      okInk = const Color(0xFF4ECCA3),
      errInk = const Color(0xFFFF6B6B),
      emberDeep = const Color(0xFFC77F1F),
      onEmber = const Color(0xFF0D0A04),
      ok = const Color(0xFF4ECCA3),
      err = const Color(0xFFFF6B6B),
      orbOpacity = 0.55,
      auroraOpacity = 0.18,
      glassFill = const Color(0x0DFFFFFF),
      glassBorder = const Color(0x14FFFFFF),
      glassShadow = const Color(0x59000000),
      seam = const Color(0xD9FFFFFF),
      seamGlow = const Color(0x99FFFFFF),
      bloom = const Color(0x8CE457D6),
      bloomOpacity = 1.0,
      emberSheen = const Color(0x47FFFFFF),
      sticker = EvaStickerPalette.colors;

  const EvaColors.light()
    : canvas = const Color(0xFFF0EEFF),
      surface = const Color(0xFFFFFFFF),
      raised = const Color(0xFFE8E4FF),
      ink = const Color(0xFF120E28),
      ink2 = const Color(0xFF5A5480),
      ink3 = const Color(0xFF9B97B8),
      line = const Color(0xFFD5D0EF),
      ember = const Color(0xFFD4891A),

      emberInk = const Color(0xFF845610),
      okInk = const Color(0xFF146C52),
      errInk = const Color(0xFFB72626),
      emberDeep = const Color(0xFFB56C0C),
      onEmber = const Color(0xFF3A1E00),
      ok = const Color(0xFF1A8C6A),
      err = const Color(0xFFD63B3B),
      orbOpacity = 0.18,
      auroraOpacity = 0.10,
      glassFill = const Color(0x0A000000),
      glassBorder = const Color(0x14000000),
      glassShadow = const Color(0x1F120E28),
      seam = const Color(0xCC9A7B19),
      seamGlow = const Color(0x809A7B19),
      bloom = const Color(0x8CE457D6),
      bloomOpacity = 0.55,
      emberSheen = const Color(0x47FFFFFF),
      sticker = EvaStickerPalette.colors;

  final Color canvas;

  final Color surface;

  final Color raised;

  final Color ink;

  final Color ink2;

  final Color ink3;

  final Color line;

  final Color ember;

  final Color emberDeep;

  final Color onEmber;

  final Color ok;

  final Color err;

  final double orbOpacity;

  final double auroraOpacity;

  final double bloomOpacity;

  final Color emberInk;

  final Color okInk;

  final Color errInk;

  final Color glassFill;

  final Color glassBorder;

  final Color glassShadow;

  final Color seam;

  final Color seamGlow;

  final Color bloom;

  final Color emberSheen;

  final Map<StickerSlot, Color> sticker;

  @override
  EvaColors copyWith({
    Color? canvas,
    Color? surface,
    Color? raised,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? line,
    Color? ember,
    Color? emberDeep,
    Color? onEmber,
    Color? ok,
    Color? err,
    Color? emberInk,
    Color? okInk,
    Color? errInk,
    double? orbOpacity,
    double? auroraOpacity,
    Color? glassFill,
    Color? glassBorder,
    Color? glassShadow,
    Color? seam,
    Color? seamGlow,
    Color? bloom,
    double? bloomOpacity,
    Color? emberSheen,
    Map<StickerSlot, Color>? sticker,
  }) => EvaColors(
    canvas: canvas ?? this.canvas,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    ink: ink ?? this.ink,
    ink2: ink2 ?? this.ink2,
    ink3: ink3 ?? this.ink3,
    line: line ?? this.line,
    ember: ember ?? this.ember,
    emberDeep: emberDeep ?? this.emberDeep,
    onEmber: onEmber ?? this.onEmber,
    ok: ok ?? this.ok,
    err: err ?? this.err,
    emberInk: emberInk ?? this.emberInk,
    okInk: okInk ?? this.okInk,
    errInk: errInk ?? this.errInk,
    orbOpacity: orbOpacity ?? this.orbOpacity,
    auroraOpacity: auroraOpacity ?? this.auroraOpacity,
    glassFill: glassFill ?? this.glassFill,
    glassBorder: glassBorder ?? this.glassBorder,
    glassShadow: glassShadow ?? this.glassShadow,
    seam: seam ?? this.seam,
    seamGlow: seamGlow ?? this.seamGlow,
    bloom: bloom ?? this.bloom,
    bloomOpacity: bloomOpacity ?? this.bloomOpacity,
    emberSheen: emberSheen ?? this.emberSheen,
    sticker: sticker ?? this.sticker,
  );

  @override
  EvaColors lerp(covariant EvaColors? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    double d(double a, double b) => a + (b - a) * t;

    return EvaColors(
      canvas: c(canvas, other.canvas),
      surface: c(surface, other.surface),
      raised: c(raised, other.raised),
      ink: c(ink, other.ink),
      ink2: c(ink2, other.ink2),
      ink3: c(ink3, other.ink3),
      line: c(line, other.line),
      ember: c(ember, other.ember),

      emberInk: c(emberInk, other.emberInk),
      okInk: c(okInk, other.okInk),
      errInk: c(errInk, other.errInk),
      emberDeep: c(emberDeep, other.emberDeep),
      onEmber: c(onEmber, other.onEmber),
      ok: c(ok, other.ok),
      err: c(err, other.err),
      orbOpacity: d(orbOpacity, other.orbOpacity),
      auroraOpacity: d(auroraOpacity, other.auroraOpacity),
      glassFill: c(glassFill, other.glassFill),
      glassBorder: c(glassBorder, other.glassBorder),
      glassShadow: c(glassShadow, other.glassShadow),
      seam: c(seam, other.seam),
      seamGlow: c(seamGlow, other.seamGlow),
      bloom: c(bloom, other.bloom),

      bloomOpacity: d(bloomOpacity, other.bloomOpacity),

      emberSheen: c(emberSheen, other.emberSheen),
      sticker: {
        for (final StickerSlot slot in StickerSlot.values)
          slot: c(EvaStickerPalette.of(slot), other.sticker[slot]!),
      },
    );
  }
}

extension EvaColorsX on BuildContext {
  EvaColors get colors {
    final ThemeData theme = Theme.of(this);
    assert(
      theme.extension<EvaColors>() != null,
      'EvaColors is missing from this ThemeData — see EvaTheme.build',
    );
    return theme.extension<EvaColors>()!;
  }
}
