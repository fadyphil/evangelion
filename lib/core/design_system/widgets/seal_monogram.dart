import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class SealMonogram extends StatelessWidget {
  const SealMonogram({
    this.size = defaultSize,
    this.letter = 'E',
    this.semanticLabel = 'Evangelion',
    super.key,
  });

  static const double defaultSize = 60;

  final double size;

  final String letter;

  final String semanticLabel;

  static const double sealGlowAlpha = 0.2;

  static const Alignment sealGlowCenter = Alignment(-0.3, -0.4);

  static const double sealGlowStop = 0.7;

  static const double sealBorderAlpha = 0.4;

  static const double sealBorderWidth = 1.5;

  static const double glyphRatio = 0.4667;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final Color ember = colors.ember;

    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: sealGlowCenter,
            radius: sealGlowStop,
            colors: <Color>[
              ember.withValues(alpha: sealGlowAlpha),
              ember.withValues(alpha: 0),
            ],
          ),
          border: Border.all(
            color: ember.withValues(alpha: sealBorderAlpha),
            width: sealBorderWidth,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(color: ember.withValues(alpha: 0.267), blurRadius: 40),
            BoxShadow(color: ember.withValues(alpha: 0.133), blurRadius: 80),
          ],
        ),
        alignment: Alignment.center,

        child: Text(
          letter,
          style: TextStyle(
            fontFamily: EvaTypography.displayFamily,
            fontSize: size * glyphRatio,
            fontWeight: FontWeight.w600,

            color: colors.onEmber,
          ),
        ),
      ),
    );
  }
}
