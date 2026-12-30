import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

const double kGlassBloomFadeStop = 0.68;
const double kGlassBloomRadius = 1.0;
const Alignment kGlassBloomCenter = Alignment(0, 1);
const double kGlassSeamWidthFactor = 0.72;
const double kGlassSeamHeight = 2;
const double kGlassSeamCornerRadius = 2;
const Alignment kGlassSeamAlignment = Alignment(0, 0.6);
const double kGlassSeamGlowBlur = 14;
const double kGlassBlurSigma = 24;

class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    this.radius = EvaRadii.card,
    this.padding = const EdgeInsets.all(EvaSpacing.card),
    this.border = true,
    this.fill,
    this.borderColor,
    this.seamAlignment,
    this.seamWidthFactor,
    this.seamTint,
    this.seam = true,
    this.onTap,
    this.semanticLabel,
    this.bloomColor,
    super.key,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final bool border;
  final Color? fill;
  final Color? borderColor;
  final Alignment? seamAlignment;
  final double? seamWidthFactor;
  final Color? seamTint;
  final bool seam;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final Color? bloomColor;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final BorderRadius borderRadius = BorderRadius.circular(radius);

    final Widget body = DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: borderRadius,
        border: border
            ? Border.all(color: borderColor ?? colors.glassBorder)
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) {
      return body;
    }
    assert(
      semanticLabel != null,
      'a tappable GlassSurface needs a semanticLabel — an unnamed button is '
      'the §14 gap this widget closes',
    );
    return Semantics(
      button: true,
      label: semanticLabel,
      child: EvaFocusRing(
        radius: radius,
        child: EvaInk(
          onPressed: onTap,
          borderRadius: borderRadius,
          child: body,
        ),
      ),
    );
  }
}
