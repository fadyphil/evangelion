import 'dart:async';
import 'dart:math' as math;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// How far the reader must pull, in **resisted** logical pixels, before letting
/// go refreshes.
///
/// 72 is the number the gesture is tuned against rather than a design-system
/// token: it is roughly a thumb's travel on the prototype's 390-wide frame
/// (`eva/redesign.html:43`), and it is the distance at which a deliberate pull
/// is distinguishable from a scroll that started at the top.
const double kEvaPullThreshold = 72;

/// The asymptote of [evaPullResistance].
///
/// The resistance is [evaPullResistance]'s Michaelis–Menten curve, so this is
/// the distance the star can never pass however long the drag is. Without it a
/// fling-sized drag would carry the star past the header and off the top of the
/// list, which reads as a rendering fault rather than as an indicator.
const double kEvaPullResistanceScale = 300;

/// The star's scale at rest, before anything is pulled.
const double kEvaPullStarMinScale = 0.4;

/// The progress at which the star is fully opaque. It fades in over the first
/// third of the pull so that a small accidental drag shows a ghost rather than a
/// hard-edged shape appearing under the finger.
const double kEvaPullFadeIn = 0.35;

/// The star's edge length. 22 is `IconActionButton`'s icon size
/// (`icon_action_button.dart`), so the indicator is the same weight as the
/// chrome it appears beside.
const double kEvaPullStarSize = 22;

/// How far past the threshold the star is held while the refresh is in flight.
///
/// Not 1.0: a star that settles **on** the threshold and then springs back reads
/// as though the gesture was never accepted. Holding it slightly beyond says
/// "armed", and the 12% is small enough that the spring back is still visible.
const double kEvaPullArmedHold = 1.12;

/// The damped distance the indicator travels for a raw drag of [raw] pixels.
///
/// ## WHY THE GESTURE IS NOT 1:1 WITH THE FINGER
///
/// A 1:1 pull is indistinguishable from a scroll — the content moves with the
/// finger and nothing says the content has run out. Damping makes the list
/// decelerate against the resistance, which is the only cue a reader gets that
/// they have reached the top and are now doing something else.
///
/// The curve is `raw / (1 + raw / scale)`: linear for the first few pixels, so a
/// small drag is not dead, and asymptotic to [kEvaPullResistanceScale], so a long
/// one is bounded. Both properties are asserted in
/// `eva_pull_to_refresh_test.dart`.
double evaPullResistance(double raw) =>
    raw <= 0 ? 0 : raw / (1 + raw / kEvaPullResistanceScale);

/// The pull as a fraction of the threshold, clamped to `0..1`.
double evaPullProgress(double pull) =>
    (pull / kEvaPullThreshold).clamp(0.0, 1.0);

/// Whether releasing at [pull] refreshes. Inclusive, so the threshold is the
/// first distance that arms rather than the first that does not.
bool evaPullArmed(double pull) => pull >= kEvaPullThreshold;

/// How far the star has turned, in radians, at [progress].
///
/// **π, and not a full turn.** A four-pointed star is symmetric under a quarter
/// turn, so 2π would be invisible and a full π ends on the same silhouette it
/// started on while its halfway pose is the 45° one the eye actually notices.
double evaStarTurnFor(double progress) => progress.clamp(0.0, 1.0) * math.pi;

/// The star's scale at [progress]. Eased out, so the first millimetre of drag
/// moves it most — a linear ramp looks stuck until the gesture is half done.
double evaStarScaleFor(double progress) =>
    kEvaPullStarMinScale +
    (1 - kEvaPullStarMinScale) *
        Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));

/// The star's opacity at [progress]: solid from [kEvaPullFadeIn] onwards.
double evaStarOpacityFor(double progress) =>
    (progress / kEvaPullFadeIn).clamp(0.0, 1.0);

/// Pull-to-refresh for a scrollable page, with the design system's star instead
/// of Material's spinner.
///
/// ## WHY THIS EXISTS RATHER THAN `RefreshIndicator`
///
/// `RefreshIndicator` cannot be re-skinned. It owns a `RefreshProgressIndicator`,
/// which is an elevation-bearing `Material` spinner — and this app's elevations
/// are all 0 (`eva_elevations.dart`), so the stock indicator is a lit disc
/// floating over a flat page. There is no builder: `RefreshIndicator` exposes
/// `color`, `backgroundColor`, `strokeWidth` and `displacement`, and nothing
/// that would let a four-pointed star take the spinner's place.
///
/// ## HOW THE PULL IS MEASURED
///
/// The single number this widget acts on is *how far past the top the reader has
/// dragged*, and there are two ways a scrollable reports it:
///
/// * **`BouncingScrollPhysics`** — which both wrapped pages set — lets
///   `ScrollMetrics.pixels` go **below** `minScrollExtent`, so the overscroll is
///   `minScrollExtent - pixels`. It emits **no** `OverscrollNotification`:
///   `BouncingScrollPhysics.applyBoundaryConditions` returns `0.0`, so the
///   framework never sees a boundary to report.
/// * **`ClampingScrollPhysics`** — the Android default — pins `pixels` at the
///   boundary and reports the unwanted movement as an `OverscrollNotification`
///   with a negative `overscroll`.
///
/// Both are accumulated into one resisted distance, because the widget must work
/// under either physics: a page that forgets to set
/// `AlwaysScrollableScrollPhysics` still pulls, it just does not pull past the
/// end of a short list.
///
/// ## WHY THE PULL IS NOT `setState`
///
/// The pull changes on every scroll frame, and a `setState` here would rebuild
/// this widget's own `Stack`, its two listeners and the `Positioned` overlay on
/// every one of those frames. The page underneath would survive — the child is
/// `widget.child`, one instance, and `Element.updateChild` short-circuits an
/// identical child — but the overlay is the only thing that actually needs to
/// rebuild, so the pull lives in a `ValueNotifier` and the spin in an
/// `AnimationController`, both consumed by a single `AnimatedBuilder` **below**
/// the child.
///
/// That is a claim about the element tree and it is measured as one:
/// `eva_pull_to_refresh_gesture_test.dart` uses `rebuild_counter.dart` to assert
/// **zero** rebuilds of `EvaPullToRefresh` and at least one of an
/// `AnimatedBuilder` for one frame of pull.
///
/// ## AND WHY IT IS NOT A ROUTE-LEVEL GESTURE
///
/// It is mounted on `/reading` and `/quiz` only. `/` is a dock tab with its own
/// vertical rhythm and three peers, and a downward drag there is a scroll before
/// it is anything else.
class EvaPullToRefresh extends StatefulWidget {
  const EvaPullToRefresh({
    required this.onRefresh,
    required this.semanticsLabel,
    required this.child,
    this.enabled = true,
    super.key,
  });

  /// The work the gesture asks for. The future's completion is what ends the
  /// animation, so an implementation that returns immediately stops the
  /// indicator before the data arrives — which is why both call sites return the
  /// cubit's or the bloc's own completion rather than firing and forgetting.
  final Future<void> Function() onRefresh;

  /// What a screen reader hears while the refresh is in flight.
  ///
  /// Required rather than defaulted, for `EvaToggleLabels`' reason: a hard-coded
  /// English string inside `core/` is the half-translated UI this app exists not
  /// to ship.
  final String semanticsLabel;

  /// The scrollable this wraps. It must be given bounded height, which both call
  /// sites do by mounting it inside an `Expanded`.
  final Widget child;

  /// Whether the gesture is armed. `/quiz` passes `false` while an answer is in
  /// flight: the bloc ignores a refresh then, and a gesture that visibly
  /// completes and does nothing is a lie.
  final bool enabled;

  @override
  State<EvaPullToRefresh> createState() => _EvaPullToRefreshState();
}

class _EvaPullToRefreshState extends State<EvaPullToRefresh>
    with TickerProviderStateMixin {
  /// The resisted pull, in logical pixels. 0 at rest.
  final ValueNotifier<double> _pull = ValueNotifier<double>(0);

  /// Whether a refresh this widget started is still in flight. Drives the spin
  /// and the announcement, and is the guard that makes one gesture one request.
  final ValueNotifier<bool> _refreshing = ValueNotifier<bool>(false);

  /// The spin, while a refresh is in flight. `repeat()`ed rather than driven by
  /// progress, because the wait has no length to be a fraction of.
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// The settle. **Unbounded**, because it is a position rather than a fraction:
  /// `AnimationController.animateWith` clamps `x(t)` to the controller's bounds,
  /// and a `0..1` controller would pin every spring to the first or last pixel.
  late final AnimationController _settle = AnimationController.unbounded(
    vsync: this,
  )..addListener(_onSettle);

  /// The distance accumulated from `OverscrollNotification`s — the clamping
  /// physics' half of the measurement, which `ScrollMetrics.pixels` cannot show.
  double _overscroll = 0;

  bool _dragging = false;

  void _onSettle() {
    final double next = math.max(_settle.value, 0);
    if (_pull.value != next) _pull.value = next;
  }

  @override
  void dispose() {
    // **Stopped before disposed.** `Ticker.dispose` asserts that it is not
    // active, and a `refresh()` that is still in flight when the reader leaves
    // the page would otherwise make leaving the page an assertion failure.
    _spin.stop();
    _settle.stop();
    _settle.dispose();
    _spin.dispose();
    _pull.dispose();
    _refreshing.dispose();
    super.dispose();
  }

  /// Whether the platform asks for reduced motion.
  bool get _reducedMotion =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  bool _onScroll(ScrollNotification notification) {
    // `depth` counts the viewports the notification has bubbled through, so a
    // nested list's own scroll must not pull this page's indicator.
    //
    // A refresh in flight silences the whole method, and that is **required**
    // rather than defensive: the scroll's own return spring keeps emitting
    // updates while the star is held, and `_track` would drag the held pull back
    // to zero underneath it. It is also what stops a second gesture from arming
    // — `_dragging` can only become true past this line.
    if (!widget.enabled || _refreshing.value || notification.depth != 0) {
      return false;
    }

    switch (notification) {
      case ScrollStartNotification(dragDetails: final DragStartDetails? drag)
          when drag != null:
        _dragging = true;
        _settle.stop();
        _overscroll = 0;
      case ScrollUpdateNotification(:final ScrollMetrics metrics):
        _track(metrics);
      case OverscrollNotification(
        :final double overscroll,
        :final ScrollMetrics metrics,
      ):
        if (overscroll < 0) {
          _overscroll += -overscroll;
          _track(metrics);
        }
      case ScrollEndNotification():
        // A **safety net**, not the trigger. The pointer-up below is what ends a
        // gesture, because `BouncingScrollPhysics` hands the release to a
        // ballistic spring and therefore emits no `ScrollEndNotification` until
        // that spring has settled — half a second after the reader let go.
        if (!_dragging) break;
        _dragging = false;
        if (_pull.value > 0) unawaited(_release());
      case ScrollNotification():
        break;
    }
    return false;
  }

  /// The gesture's end. A raw `Listener` rather than a scroll notification, for
  /// the reason the `ScrollEndNotification` arm gives: on the bouncing physics
  /// both pages set, the drag ends into a spring and the scroll's own "ended"
  /// notification arrives long after the finger has gone.
  ///
  /// **No `_refreshing` check here.** While a refresh is in flight `_onScroll`
  /// returns before it can set `_dragging`, so a second gesture never arrives
  /// here armed. `_startRefresh` keeps its own guard as the last line of defence
  /// for a release path added later; this method does not need a third copy.
  void _onPointerEnded(PointerEvent event) {
    if (!widget.enabled || !_dragging) return;
    _dragging = false;
    if (_pull.value <= 0) return;
    unawaited(_release());
  }

  void _track(ScrollMetrics metrics) {
    final double past = math.max(metrics.minScrollExtent - metrics.pixels, 0);
    _pull.value = evaPullResistance(past + _overscroll);
  }

  /// End of a gesture: refresh if the pull is past the threshold, otherwise
  /// spring the star away.
  Future<void> _release() async {
    if (!evaPullArmed(_pull.value)) {
      _springTo(0);
      return;
    }
    await _startRefresh();
  }

  Future<void> _startRefresh() async {
    if (_refreshing.value) return;
    _refreshing.value = true;

    final bool still = _reducedMotion;
    const double hold = kEvaPullThreshold * kEvaPullArmedHold;
    if (still) {
      _pull.value = hold;
    } else {
      unawaited(_spin.repeat());
      _springTo(hold);
    }

    try {
      await widget.onRefresh();
    } on Object catch (error, stack) {
      // **Reported, not swallowed, and never re-thrown.** The future is
      // `unawaited` at the gesture, so an escaping error would reach the zone
      // with no widget on the stack to explain it; `FlutterError.reportError` is
      // the channel Flutter reserves for exactly this, and it reaches the test
      // framework, the console and the platform's error handler in turn.
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'evangelion',
          context: ErrorDescription('while running EvaPullToRefresh.onRefresh'),
        ),
      );
    } finally {
      if (mounted) {
        _spin
          ..stop()
          ..value = 0;
        _refreshing.value = false;
        _springTo(0);
      }
    }
  }

  /// Springs the pull to [target] from wherever it currently is — the whole
  /// point of a spring here rather than a curve: the reader lets go at an
  /// arbitrary distance and the indicator has to land from there.
  void _springTo(double target) {
    _settle.stop();
    if (_reducedMotion) {
      _pull.value = target;
      return;
    }
    _settle.animateWith(
      SpringSimulation(EvaMotion.pullSpring, _pull.value, target, 0),
    );
  }

  @override
  Widget build(BuildContext context) => Stack(
    // `passthrough` rather than `expand`: the child is a scrollable and must
    // receive exactly the constraints its page gave this widget.
    fit: StackFit.passthrough,
    children: <Widget>[
      Listener(
        onPointerUp: _onPointerEnded,
        onPointerCancel: _onPointerEnded,
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
      ),
      Positioned.fill(
        child: IgnorePointer(
          child: _PullIndicator(
            pull: _pull,
            refreshing: _refreshing,
            spin: _spin,
            label: widget.semanticsLabel,
            still: _reducedMotion,
            color: context.colors.ink,
          ),
        ),
      ),
    ],
  );
}

/// The star, and nothing else. Rebuilds on the pull and the spin and **not** on
/// the page's state — see `EvaPullToRefresh`'s note on rebuild cost.
class _PullIndicator extends StatelessWidget {
  const _PullIndicator({
    required this.pull,
    required this.refreshing,
    required this.spin,
    required this.label,
    required this.still,
    required this.color,
  });

  final ValueNotifier<double> pull;

  final ValueNotifier<bool> refreshing;

  final AnimationController spin;

  final String label;

  final bool still;

  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge(<Listenable>[pull, refreshing, spin]),
    builder: (BuildContext context, Widget? child) {
      final double travel = pull.value;
      final double progress = evaPullProgress(travel);
      final bool busy = refreshing.value;

      // A **held** star is at full progress even if the spring has not quite
      // caught up yet, so the announcement and the shape agree.
      final double turn =
          evaStarTurnFor(busy ? 1 : progress) +
          (busy && !still ? spin.value * 2 * math.pi : 0);

      return Semantics(
        // Only while busy: an announcement of "refreshing" on every frame of a
        // drag would be a screen reader reading the same sentence sixty times.
        liveRegion: busy,
        label: busy ? label : null,
        child: Align(
          alignment: Alignment.topCenter,
          child: Transform.translate(
            offset: Offset(0, travel - kEvaPullStarSize),
            child: Opacity(
              opacity: busy ? 1 : evaStarOpacityFor(progress),
              child: Transform.rotate(
                angle: turn,
                child: Transform.scale(
                  scale: busy ? 1 : evaStarScaleFor(progress),
                  child: FourPointedStar(size: kEvaPullStarSize, color: color),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
