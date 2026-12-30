import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class HueSwatch extends StatelessWidget {
  const HueSwatch({required this.hue, super.key});

  final int hue;

  static const double diameter = 16;

  static const double glowBlur = 10;

  @override
  Widget build(BuildContext context) {
    final Color swatch = hue.swatchColor;
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        color: swatch,

        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[BoxShadow(color: swatch, blurRadius: glowBlur)],
      ),
    );
  }
}
