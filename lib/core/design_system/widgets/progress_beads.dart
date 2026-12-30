import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

enum ProgressBeadState { done, current, upcoming }

ProgressBeadState beadStateAt({
  required int index,
  required int total,
  required int completed,
  required int current,
}) {
  if (index < 0 || total <= 0 || index >= total) {
    return ProgressBeadState.upcoming;
  }
  final int done = completed.clamp(0, total);
  if (index < done) return ProgressBeadState.done;
  if (index == current) return ProgressBeadState.current;
  return ProgressBeadState.upcoming;
}

List<ProgressBeadState> beadStates({
  required int total,
  required int completed,
  required int current,
}) {
  final int count = total.clamp(0, 1 << 20);

  final int done = completed.clamp(0, count);
  return <ProgressBeadState>[
    for (int i = 0; i < count; i++)
      beadStateAt(index: i, total: count, completed: done, current: current),
  ];
}

const double kProgressBeadSize = 8;

const double kProgressBeadCurrentWidth = 26;

const double kProgressBeadGap = 6;

const double kProgressBeadRadius = EvaRadii.chip;

const double kProgressBeadCurrentGlowBlur = 12;

const double kProgressBeadCurrentGlowAlpha = 0.7;

const Duration kProgressBeadPulsePeriod = Duration(milliseconds: 1600);

const double kProgressBeadPulseOpacity = 0.55;

double progressBeadWidthAt(ProgressBeadState state) => switch (state) {
  ProgressBeadState.current => kProgressBeadCurrentWidth,
  ProgressBeadState.done || ProgressBeadState.upcoming => kProgressBeadSize,
};

double progressBeadsWidth(Iterable<ProgressBeadState> states) {
  final int count = states.length;
  if (count == 0) return 0;
  return states.fold<double>(
        0,
        (double sum, ProgressBeadState state) =>
            sum + progressBeadWidthAt(state),
      ) +
      kProgressBeadGap * (count - 1);
}

double progressBeadPulseOpacityAt(double elapsedSeconds) {
  final double phase =
      (elapsedSeconds * 1000 / kProgressBeadPulsePeriod.inMilliseconds) % 1.0;

  final double triangle = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
  return 1 - (1 - kProgressBeadPulseOpacity) * triangle;
}

class ProgressBeads extends StatelessWidget {
  const ProgressBeads({
    required this.total,
    required this.completed,
    required this.current,
    this.semanticLabel = 'Progress',
    super.key,
  });

  final int total;

  final int completed;

  final int current;

  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final List<ProgressBeadState> states = beadStates(
      total: total,
      completed: completed,
      current: current,
    );
    if (states.isEmpty) {
      return const SizedBox.shrink();
    }

    return Semantics(
      container: true,

      label: '$semanticLabel: ${completed.clamp(0, total)} of $total complete',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < states.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: kProgressBeadGap),
            _Bead(state: states[i], colors: colors),
          ],
        ],
      ),
    );
  }
}

class _Bead extends StatelessWidget {
  const _Bead({required this.state, required this.colors});

  final ProgressBeadState state;
  final EvaColors colors;

  @override
  Widget build(BuildContext context) {
    final (Color fill, List<BoxShadow> glow) = switch (state) {
      ProgressBeadState.done => (
        colors.ember.withValues(alpha: 0.45),

        const <BoxShadow>[],
      ),

      ProgressBeadState.current => (
        colors.ember,
        <BoxShadow>[
          BoxShadow(
            color: colors.ember.withValues(
              alpha: kProgressBeadCurrentGlowAlpha,
            ),
            blurRadius: kProgressBeadCurrentGlowBlur,
          ),
        ],
      ),

      ProgressBeadState.upcoming => (
        colors.ink.withValues(alpha: 0.14),
        const <BoxShadow>[],
      ),
    };

    final Widget face = Container(
      width: progressBeadWidthAt(state),
      height: kProgressBeadSize,
      decoration: BoxDecoration(
        color: fill,

        borderRadius: const BorderRadius.all(
          Radius.circular(kProgressBeadRadius),
        ),

        boxShadow: glow,
      ),
    );

    if (state != ProgressBeadState.current) return face;

    if (MediaQuery.disableAnimationsOf(context)) return face;
    final Listenable repaint = NeuralMotionScope.of(context).repaint;
    return ListenableBuilder(
      listenable: repaint,
      builder: (BuildContext context, Widget? inner) => Opacity(
        opacity: progressBeadPulseOpacityAt(
          NeuralMotionScope.of(context).lumen.seconds,
        ),
        child: inner,
      ),
      child: face,
    );
  }
}
