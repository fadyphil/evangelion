import 'package:flutter/widgets.dart';

enum LumenShaderTier { off, noShafts, full }

const double kShaftsPixelBudget = 2000000;

const double kNarrowViewport = 360;

abstract final class LumenTiers {
  static LumenShaderTier resolve({
    required Size size,
    required bool animationsEnabled,
    LumenShaderTier? override,
  }) {
    if (!animationsEnabled) return LumenShaderTier.off;
    return override ?? _forSize(size);
  }

  static LumenShaderTier _forSize(Size size) {
    if (size.shortestSide < kNarrowViewport) return LumenShaderTier.off;
    return size.width * size.height <= kShaftsPixelBudget
        ? LumenShaderTier.full
        : LumenShaderTier.noShafts;
  }
}
