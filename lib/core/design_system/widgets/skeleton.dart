import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

class EvaSkeleton extends StatelessWidget {
  const EvaSkeleton({required this.label, required this.child, super.key})
    : _mode = _SkeletonMode.bones;

  const EvaSkeleton.content({
    required this.label,
    required this.child,
    super.key,
  }) : _mode = _SkeletonMode.content;

  final String label;

  final Widget child;

  final _SkeletonMode _mode;

  static const double highlightMix = 0.18;

  static const double lineHeight = 13;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final Color base = colors.raised;
    final Color highlight = Color.lerp(base, colors.ink, highlightMix)!;
    final bool still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final PaintingEffect effect = still
        ? SolidColorEffect(color: base)
        : ShimmerEffect(
            baseColor: base,
            highlightColor: highlight,
            duration: EvaMotion.skeletonShimmer,
          );

    return Semantics(
      container: true,
      liveRegion: true,
      label: label,
      child: ExcludeSemantics(
        child: switch (_mode) {
          _SkeletonMode.bones => Skeletonizer.zone(
            effect: effect,
            child: child,
          ),
          _SkeletonMode.content => Skeletonizer(effect: effect, child: child),
        },
      ),
    );
  }
}

enum _SkeletonMode { bones, content }

class EvaBoneLine extends StatelessWidget {
  const EvaBoneLine({
    this.width,
    this.height = EvaSkeleton.lineHeight,
    this.radius = EvaRadii.chip,
    super.key,
  });

  final double? width;

  final double height;

  final double radius;

  @override
  Widget build(BuildContext context) => Bone(
    width: width,
    height: height,
    borderRadius: BorderRadius.circular(radius),
  );
}

class EvaBoneBlock extends StatelessWidget {
  const EvaBoneBlock({
    required this.height,
    this.width,
    this.radius = EvaRadii.card,
    super.key,
  });

  final double? width;

  final double height;

  final double radius;

  @override
  Widget build(BuildContext context) => Bone(
    width: width,
    height: height,
    borderRadius: BorderRadius.circular(radius),
  );
}

class EvaBoneCircle extends StatelessWidget {
  const EvaBoneCircle({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Bone.circle(size: size);
}
