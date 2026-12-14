import 'dart:ui' as ui;

import 'package:evangelion/core/design_system/effects/lumen_clock.dart';
import 'package:evangelion/core/design_system/effects/lumen_program.dart';
import 'package:evangelion/core/design_system/effects/lumen_uniforms.dart';
import 'package:flutter/widgets.dart';

class LumenCanvas extends CustomPainter {
  LumenCanvas({
    required LumenProgram program,
    required LumenUniforms uniforms,
    required LumenClock clock,
  }) : this.source(
         program: program,
         source: FixedLumenUniforms(uniforms, clock),
       );

  LumenCanvas.source({
    required this.program,
    required LumenUniformSource source,
  }) : _source = source,
       super(repaint: source);

  final LumenUniformSource _source;
  final LumenProgram program;
  ui.FragmentShader? _shader;
  ui.Image? _image;
  final ui.Paint _blit = ui.Paint()..filterQuality = FilterQuality.low;
  final ui.Paint _paint = ui.Paint();
  ColorFilter? colorFilter;

  LumenUniformSource get source => _source;
  LumenClock get clock => _source.clock;

  @visibleForTesting
  ui.FragmentShader? get debugShader => _shader;

  @visibleForTesting
  LumenUniforms resolveAt(Size size) => source.tableAt(size);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    const double kBakeScale = 1.0;
    final double bakedWidth = size.width * kBakeScale;
    final double bakedHeight = size.height * kBakeScale;
    final LumenUniforms resolved = resolveAt(size);
    final ui.FragmentShader shader = _shader ??= program.newShader();

    shader
      ..setFloat(UniformSlot.uResX.index, resolved.resX)
      ..setFloat(UniformSlot.uResY.index, resolved.resY)
      ..setFloat(UniformSlot.uTime.index, resolved.time)
      ..setFloat(UniformSlot.uShape.index, resolved.shape.toDouble())
      ..setFloat(UniformSlot.uSpread.index, resolved.spread)
      ..setFloat(UniformSlot.uStr.index, resolved.rays)
      ..setFloat(UniformSlot.uPtrX.index, resolved.pointerX)
      ..setFloat(UniformSlot.uPtrY.index, resolved.pointerY)
      ..setFloat(UniformSlot.uPtrI.index, resolved.pointerIntensity)
      ..setFloat(UniformSlot.uInt.index, resolved.intensity)
      ..setFloat(UniformSlot.uSpike.index, resolved.spike)
      ..setFloat(UniformSlot.uHueX.index, resolved.hue.r)
      ..setFloat(UniformSlot.uHueY.index, resolved.hue.g)
      ..setFloat(UniformSlot.uHueZ.index, resolved.hue.b)
      ..setFloat(UniformSlot.uMelt.index, resolved.melt)
      ..setFloat(UniformSlot.uHue2X.index, resolved.hue2.r)
      ..setFloat(UniformSlot.uHue2Y.index, resolved.hue2.g)
      ..setFloat(UniformSlot.uHue2Z.index, resolved.hue2.b)
      ..setFloat(UniformSlot.uHue3X.index, resolved.hue3.r)
      ..setFloat(UniformSlot.uHue3Y.index, resolved.hue3.g)
      ..setFloat(UniformSlot.uHue3Z.index, resolved.hue3.b)
      ..setFloat(UniformSlot.uWhite.index, resolved.white)
      ..setFloat(UniformSlot.uLight.index, resolved.light)
      ..setFloat(UniformSlot.uDots.index, resolved.dots);

    _paint.shader = shader;

    final ui.PictureRecorder rec = ui.PictureRecorder();
    Canvas(rec)
      ..scale(kBakeScale)
      ..drawRect(Offset.zero & size, _paint);

    final ui.Picture pic = rec.endRecording();
    final ui.Image img = pic.toImageSync(bakedWidth.ceil(), bakedHeight.ceil());
    _image?.dispose();
    _image = img;
    _blit.colorFilter = colorFilter;

    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Offset.zero & size,
      _blit,
    );
  }

  @override
  bool shouldRepaint(LumenCanvas oldDelegate) =>
      !identical(oldDelegate.program, program) || oldDelegate.source != source;

  void disposeResources() {
    _image?.dispose();
    _shader?.dispose();
  }

  @override
  String toString() =>
      'LumenCanvas(program: $program, time: ${clock.seconds} s)';
}

abstract interface class LumenUniformSource extends Listenable {
  LumenClock get clock;

  LumenUniforms tableAt(Size size);
}

final class FixedLumenUniforms implements LumenUniformSource {
  FixedLumenUniforms(this.uniforms, this.clock);

  final LumenUniforms uniforms;

  @override
  final LumenClock clock;

  @override
  LumenUniforms tableAt(Size size) => uniforms.copyWith(
    resX: size.width,
    resY: size.height,
    time: clock.seconds,
  );

  @override
  void addListener(VoidCallback listener) => clock.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => clock.removeListener(listener);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FixedLumenUniforms &&
          other.uniforms == uniforms &&
          identical(other.clock, clock);

  @override
  int get hashCode => Object.hash(uniforms, identityHashCode(clock));

  @override
  String toString() => 'FixedLumenUniforms(${uniforms.toString()})';
}
