import 'package:evangelion/core/design_system/effects/lumen_uniforms.dart';
import 'package:material_ui/material_ui.dart';

Color hueSwatchColor(int hue) {
  final HslRgb rgb = hslToRgb(h: hue.toDouble(), s: 70, l: 62);
  return Color.fromARGB(
    255,
    (rgb.r * 255).round(),
    (rgb.g * 255).round(),
    (rgb.b * 255).round(),
  );
}

extension HueSwatchColour on int {
  Color get swatchColor => hueSwatchColor(this);
}
