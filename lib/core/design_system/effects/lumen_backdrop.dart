import 'package:evangelion/core/design_system/effects/lumen_background.dart';
import 'package:evangelion/core/design_system/tokens/eva_colors.dart';
import 'package:flutter/widgets.dart';

/// The app's **one** ambient layer, mounted above the router.
///
/// ## WHY THIS EXISTS
///
/// The prototype mounts a single `<canvas id="amb">` as a **sibling** of its
/// route sections (`eva/redesign.html:498`, routes from `:503`), and its route
/// transition transforms and fades `.route` alone (`:128`). The aurora
/// therefore never moves, scales, or fades when the reader navigates.
///
/// This client had one [LumenBackground] **per screen** — `NeuralScaffold`
/// mounts it as the first child of the screen's `Stack` — so the aurora was a
/// child of the route and inherited the route transition. Two consequences:
///
/// * during a push or pop **both routes paint**: `TransitionRoute` clears the
///   overlay entry's `opaque` flag for the duration of the animation
///   (`packages/flutter/lib/src/widgets/routes.dart:293-308`), so the same
///   full-screen shader was rasterised twice per painted frame;
/// * the aurora slid, scaled, and faded with the page, which is a visible
///   divergence from the prototype.
///
/// Mounting it here — in `MaterialApp.builder`, above the `Navigator` — makes
/// it a sibling of the routes in this client too. Pages become transparent
/// through [LumenBackdropScope], and the transition animates only what the
/// reader is actually navigating between.
///
/// ## WHAT IT PAINTS, AND WHY THE CANVAS IS HERE
///
/// The stack is the prototype's `.screen` (`:45` — `background: var(--void-1)`,
/// `position: relative`): the canvas fill, then the ambient, then the app.
/// [LumenBackground] paints the canvas **only in its fallback arm**
/// (`lumen_background.dart:88-90`), so the fill under the shader has to live
/// here — it used to be the `Scaffold`'s `backgroundColor`
/// (`neural_scaffold.dart:313`). The ambient's own inset is `:46`
/// (`.screen canvas{position:absolute;inset:0}`), which is why the `Stack` is
/// `StackFit.expand`.
///
/// The `ColoredBox` is also what keeps the fallback honest: a reader who turns
/// the shader off in the Workshop gets a flat canvas, exactly as before.
class LumenBackdrop extends StatelessWidget {
  /// Wraps [child] in the app's canvas and ambient.
  const LumenBackdrop({required this.child, super.key});

  /// The app — normally the router.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LumenBackdropScope(
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // `eva/redesign.html:45` — `.screen{…background:var(--void-1)}`, the
          // screen root's fill, which the `Scaffold` used to paint.
          ColoredBox(color: context.colors.canvas),
          // **`const` is load-bearing.** `Element.updateChild` short-circuits
          // when the new widget is identical to the old one, and a const
          // widget is canonical — so a rebuild of this widget (a font-step
          // change, a theme change) stops here instead of rebuilding the
          // ambient's `CustomPaint` and `RepaintBoundary` widgets.
          const LumenBackground(),
          child,
        ],
      ),
    );
  }
}

/// Announces that a [LumenBackdrop] is above this subtree.
///
/// **A presence flag, not a value.** The backdrop has nothing to pass down:
/// the tier is resolved from `MediaQuery` by [LumenBackground], the scene and
/// the preferences are already app-global (`NeuralMotionScope`,
/// `LumenPreferencesScope`, both above `MaterialApp`), and the canvas colour
/// comes from the theme. So the only question a page asks is "is there one
/// above me?", and the answer cannot change while the app is running.
///
/// Read with [isPresent], which uses `getInheritedWidgetOfExactType` — a
/// **non-dependent** lookup. A dependent lookup would register every page as a
/// dependent of a widget that never notifies, which is a subscription with no
/// publisher.
class LumenBackdropScope extends InheritedWidget {
  /// Marks [child] as living under a [LumenBackdrop].
  const LumenBackdropScope({required super.child, super.key});

  /// Whether a [LumenBackdrop] is above [context].
  ///
  /// `false` for a standalone page — a widget test, a preview, a harness —
  /// which is why `NeuralScaffold` keeps its local ambient in that case.
  static bool isPresent(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LumenBackdropScope>() != null;

  @override
  bool updateShouldNotify(LumenBackdropScope oldWidget) => false;
}
