import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

/// The notice that the passage on screen is an older one: persisted
/// yesterday, served because fetching today's failed (offline past
/// midnight), flagged by `ScriptureText.isStale`.
///
/// ## A SENTENCE, NOT A TAG
///
/// The label is a full instruction — whose words these are, and what to do
/// when a connection returns — rather than a bare "Stale" chip, because a
/// reader who cannot fetch today still needs to know these verses are real
/// but not today's, and that pulling down is the way to check. It disappears
/// the moment a fresh fetch lands, since the cubit then carries a passage
/// with `isStale` false.
///
/// Mounted only by `/reading`'s ready arm, above the verse list and outside
/// the scroll, so it stays put while the verses move under it.
class StaleReadingChip extends StatelessWidget {
  const StaleReadingChip({required this.label, super.key});

  /// The sentence the reader acts on. Required rather than defaulted, for
  /// the design system's reason: a hard-coded English string in a widget is
  /// the half-translated UI this app exists not to ship.
  final String label;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: 26,
        end: 26,
        top: 10,
        bottom: 2,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.ember.withValues(alpha: 0.45)),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.history, size: 16, color: colors.emberInk),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: EvaTypography.textTheme(colors).bodySmall!
                        .copyWith(color: colors.ink2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
