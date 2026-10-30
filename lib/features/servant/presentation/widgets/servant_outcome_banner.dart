import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/material.dart';

/// The success answer of a servant action — one banner for the whole portal,
/// because both actions answer the same way: a sentence from the server,
/// which is why the sentence is kept verbatim and the banner adds only what
/// the words cannot say by themselves.
///
/// What the banner adds over the plain text it replaces:
///
/// * **a check, in the palette's own "done" ink** — the schedule's and the
///   editor's success answers were previously the same typography as their
///   neighbours, indistinguishable from a warning;
/// * **a live region** — the answer arrives after a wait, so a screen reader
///   must hear it rather than have it appear silently below the fold of the
///   button that was pressed;
/// * **a reveal** — `MotionMoment.routine`, re-triggered by the message, so
///   a second success is announced and shown again rather than sitting
///   already-old under the first one.
///
/// `trigger` is the message and not a bool: two different successes with the
/// same server text are the same announcement, and a change is what re-plays.
class ServantOutcomeBanner extends StatelessWidget {
  const ServantOutcomeBanner({required this.message, super.key});

  final String message;

  static const double checkSize = 20;

  static const double checkGap = EvaSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: EvaSpacing.md),
        child: EvaAnimate(
          trigger: message,
          effects: MotionMoment.routine.entrance(const Offset(0, 0.05)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  Icons.check_circle_outline,
                  size: checkSize,
                  color: colors.okInk,
                ),
              ),
              const SizedBox(width: checkGap),
              Expanded(
                child: Text(
                  message,
                  style: arabicAware(
                    Theme.of(context).textTheme.bodyMedium!,
                    direction,
                  ).copyWith(color: colors.ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
