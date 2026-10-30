import 'package:flutter/material.dart';

/// Centers the portal's content in a column no wider than [maxWidth].
///
/// The reader's app is a phone app; the servant portal is the one surface an
/// adult opens on a desktop — the Linux build is a dev target and the web
/// shell has no width ceiling — and without this every form on these four
/// screens stretches edge to edge, which reads as a mock-up the moment the
/// window is wider than a phone.
///
/// The value is a content width rather than a breakpoint: below [maxWidth]
/// nothing changes at all — every screen keeps the shape it shipped with on
/// a 320px phone — and above it the content simply stops growing and
/// centers, so the one number answers every width there is.
class ServantColumn extends StatelessWidget {
  const ServantColumn({required this.child, super.key});

  final Widget child;

  /// The widest the portal's content ever gets.
  ///
  /// 560 is a form width rather than a device width: the schedule form's
  /// paired chapter-and-verse fields have room to sit side by side at 272
  /// each, and the report's roster rows top out at a line length a servant
  /// can scan without moving their eyes. It is deliberately narrower than
  /// the quiz prompt's measure so the two halves of the app agree that
  /// reading text gets more width than filling a form.
  static const double maxWidth = 560;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
