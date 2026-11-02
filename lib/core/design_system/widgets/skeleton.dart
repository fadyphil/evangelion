import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

/// The design system's **loading** grammar: bones in place of the content that
/// has not arrived.
///
/// Two modes, and the difference is what the widget shades:
///
/// * [EvaSkeleton] — a **zone**. Only the [Bone] widgets inside it are painted,
///   so a screen composes its placeholder out of `EvaBoneLine`, `EvaBoneBlock`
///   and `EvaBoneCircle` at the real widgets' own constants. Nothing here
///   guesses a layout: the skeleton is the screen's structure with the data
///   missing.
/// * [EvaSkeleton.content] — a **content** shade. A real subtree is built with
///   placeholder values and painted as one, which is what a screen wants when
///   its loaded arm takes a whole report object (the servant roster).
///
/// The label is announced once, and the bones themselves are excluded: a screen
/// reader should hear "loading the passage", not thirty unlabelled boxes.
///
/// Reduced motion substitutes a flat [SolidColorEffect] over the same bones
/// rather than dropping the placeholder — the shape is information, and the
/// shimmer is decoration.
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

/// One **line** of a skeleton: a bar standing in for a run of prose.
///
/// The default height is [EvaSkeleton.lineHeight] — a body line's **glyph
/// core**, not its whole line box. A bone that filled the box would read as a
/// filled panel rather than as text that has not arrived yet.
///
/// A null [width] fills the parent, which is what a line inside an `Expanded`
/// or a stretched column wants; a prose line that should stop short does it
/// with a [FractionallySizedBox] around this, at the fraction the real run
/// ends on.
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

/// One **block** of a skeleton: a card, an option, a podium bar.
///
/// The default radius is [EvaRadii.card], so a block standing in for a card is
/// shaped like the card it replaces. A block that stands for something else —
/// the quiz's CTA pill, the row divider — passes that thing's own radius.
class EvaBoneBlock extends StatelessWidget {
  const EvaBoneBlock({
    this.width,
    required this.height,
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

/// One **circle** of a skeleton: an orb, a medal, a rank mark.
///
/// `Bone.circle` rather than a rounded rectangle, because the shape is the
/// point: a square bone where the reader will get a circle reads as a different
/// element rather than as the same element still loading.
class EvaBoneCircle extends StatelessWidget {
  const EvaBoneCircle({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Bone.circle(size: size);
}
