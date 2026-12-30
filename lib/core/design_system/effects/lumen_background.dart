import 'package:evangelion/core/design_system/effects/lumen_canvas.dart';
import 'package:evangelion/core/design_system/effects/lumen_preferences.dart';
import 'package:evangelion/core/design_system/effects/lumen_program.dart';
import 'package:evangelion/core/design_system/effects/lumen_scene.dart';
import 'package:evangelion/core/design_system/effects/lumen_tier.dart';
import 'package:evangelion/core/design_system/effects/neural_motion.dart';
import 'package:evangelion/core/design_system/tokens/eva_colors.dart';
import 'package:material_ui/material_ui.dart';

class LumenBackground extends StatefulWidget {
  const LumenBackground({this.tier, super.key});

  final LumenShaderTier? tier;

  @override
  State<LumenBackground> createState() => _LumenBackgroundState();
}

class _LumenBackgroundState extends State<LumenBackground> {
  LumenProgram? _program;

  LumenCanvas? _canvas;

  LumenScene? _scene;

  @override
  void initState() {
    super.initState();
    final LumenProgram? loaded = LumenProgram.loaded();
    if (loaded != null) {
      _program = loaded;
      return;
    }

    LumenProgram.load().then((LumenProgram program) {
      if (!mounted) return;
      setState(() => _program = program);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final LumenScene scene = NeuralMotionScope.of(context).lumenScene;
    final LumenPreferences? preferences = LumenPreferencesScope.maybeOf(
      context,
    );
    final Brightness brightness = Theme.of(context).brightness;
    final LumenShaderTier tier = _shaderTier(brightness);

    if (!identical(scene, _scene)) {
      _scene = scene;

      _canvas = null;
    }
    scene.retarget(
      preferences: preferences ?? const LumenPreferences(),
      light: brightness == Brightness.light,
      shaftsAllowed: tier == LumenShaderTier.full,
    );
  }

  LumenShaderTier _shaderTier(Brightness brightness) {
    assert(
      brightness == Brightness.light || brightness == Brightness.dark,
      'the theme carries one of two brightnesses',
    );
    return LumenTiers.resolve(
      size: MediaQuery.sizeOf(context),
      animationsEnabled: !MediaQuery.disableAnimationsOf(context),
      override: widget.tier,
    );
  }

  bool get _paintsAurora {
    if (_program == null) return false;
    if (_scene == null) return false;
    final LumenPreferences? preferences = LumenPreferencesScope.maybeOf(
      context,
    );

    if (preferences == null) return false;
    if (!preferences.enabled) return false;
    return _shaderTier(Theme.of(context).brightness) != LumenShaderTier.off;
  }

  @override
  Widget build(BuildContext context) {
    if (!_paintsAurora) {
      return ColoredBox(color: context.colors.canvas);
    }
    final LumenScene scene = _scene!;
    final LumenCanvas canvas = _canvas ??= LumenCanvas.source(
      program: _program!,
      source: scene,
    );
    final Brightness brightness = Theme.of(context).brightness;

    canvas.colorFilter = (brightness == Brightness.light)
        ? ColorFilter.matrix(lumenMultiplyMatrix(context.colors.canvas))
        : null;

    return RepaintBoundary(
      child: CustomPaint(painter: canvas, isComplex: true, willChange: true),
    );
  }

  @override
  void dispose() {
    _canvas?.disposeResources();
    _canvas = null;
    super.dispose();
  }
}

List<double> lumenMultiplyMatrix(Color colour) => <double>[
  colour.r,
  0,
  0,
  0,
  0,
  0,
  colour.g,
  0,
  0,
  0,
  0,
  0,
  colour.b,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
];
