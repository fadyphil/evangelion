import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/curtain_shape.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const List<double> curtainStops = <double>[0, 0.22, 0.46, 1];

const List<double> curtainAlphasDark = <double>[0, 0.30, 0.80, 0.92];

const List<double> curtainAlphasLight = <double>[0, 0.35, 0.82, 0.94];

const List<double> curtainSideStops = <double>[0, 0.2, 0.8, 1];

const double curtainSideAlphaDark = 0.88;

const double curtainSideAlphaLight = 0.9;

class NeuralScaffold extends StatelessWidget {
  const NeuralScaffold({
    required this.child,
    this.scrollable = false,
    this.padding = const EdgeInsets.symmetric(horizontal: EvaSpacing.lg),
    this.overlay,
    this.bottomFade = false,
    this.curtain = CurtainShape.bottom,
    this.tier,
    super.key,
  });

  final Widget child;

  final bool scrollable;

  final EdgeInsets padding;

  final Widget? overlay;

  final bool bottomFade;

  void _trackPointer(BuildContext context, Size size, Offset local) {
    NeuralMotionScope.of(context).lumenScene.pointer.value = lumenPointerFor(
      size: size,
      local: local,
    );
  }

  void _resetPointer(BuildContext context) {
    NeuralMotionScope.of(context).lumenScene.pointer.value = kLumenNoPointer;
  }

  final CurtainShape curtain;

  final LumenShaderTier? tier;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    final bool hasBackdrop = LumenBackdropScope.isPresent(context);
    assert(
      !hasBackdrop || tier == null,
      'A NeuralScaffold under a LumenBackdrop may not pass tier:. The app owns '
      'the ambient; mount a local LumenBackground outside the backdrop scope.',
    );

    final Brightness brightness = Theme.of(context).brightness;

    return Scaffold(
      backgroundColor: hasBackdrop ? Colors.transparent : colors.canvas,

      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) =>
              Listener(
                onPointerHover: (PointerEvent event) => _trackPointer(
                  context,
                  constraints.biggest,
                  event.localPosition,
                ),
                onPointerMove: (PointerEvent event) => _trackPointer(
                  context,
                  constraints.biggest,
                  event.localPosition,
                ),

                onPointerUp: (PointerEvent event) {
                  if (event.kind == PointerDeviceKind.touch) {
                    _resetPointer(context);
                  }
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (!hasBackdrop) LumenBackground(tier: tier),
                    SafeArea(
                      child: Padding(
                        padding: padding,
                        child: scrollable
                            ? SingleChildScrollView(
                                physics: const BouncingScrollPhysics(),
                                child: child,
                              )
                            : child,
                      ),
                    ),
                    if (overlay case final Widget over)
                      Positioned.fill(child: over),
                    if (bottomFade)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,

                        height: kNeuralScaffoldFadeHeight(constraints),
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: kNeuralCurtain(
                                curtain,
                                colors,
                                brightness,
                              ),
                            ),
                          ),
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

LinearGradient kNeuralCurtain(
  CurtainShape shape,
  EvaColors colors,
  Brightness brightness,
) => switch (shape) {
  CurtainShape.top => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: curtainRamp(colors, curtainAlphasFor(brightness)),
    stops: curtainStops,
  ),

  CurtainShape.bottom => LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: curtainRamp(colors, curtainAlphasFor(brightness)),
    stops: curtainStops,
  ),

  CurtainShape.sides => LinearGradient(
    colors: curtainSideRamp(
      colors,
      brightness == Brightness.dark
          ? curtainSideAlphaDark
          : curtainSideAlphaLight,
    ),
    stops: curtainSideStops,
  ),

  CurtainShape.shafts => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: curtainRamp(colors, curtainAlphasFor(brightness)),
    stops: curtainStops,
  ),
};

List<Color> curtainSideRamp(EvaColors colors, double alpha) => <Color>[
  colors.canvas.withValues(alpha: alpha),
  colors.canvas.withValues(alpha: 0),
  colors.canvas.withValues(alpha: 0),
  colors.canvas.withValues(alpha: alpha),
];

List<double> curtainAlphasFor(Brightness brightness) =>
    brightness == Brightness.dark ? curtainAlphasDark : curtainAlphasLight;

List<Color> curtainRamp(EvaColors colors, List<double> alphas) => <Color>[
  for (final double alpha in alphas) colors.canvas.withValues(alpha: alpha),
];

double kNeuralScaffoldFadeHeight(BoxConstraints constraints) {
  const double prototypeWidth = 390;
  const double ctaBlock = 104;
  final double scale = constraints.maxWidth > 0
      ? constraints.maxWidth / prototypeWidth
      : 1.0;

  return ctaBlock * scale;
}
