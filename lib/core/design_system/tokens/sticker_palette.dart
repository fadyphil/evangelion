import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter/painting.dart';

enum StickerSlot { sky, lavender, pink, coral, teal, leaf, sun }

@immutable
abstract final class EvaStickerPalette {
  static const Map<StickerSlot, Color> colors = <StickerSlot, Color>{
    StickerSlot.sky: Color(0xFF7CC4F0),
    StickerSlot.lavender: Color(0xFFB79CF0),
    StickerSlot.pink: Color(0xFFF58FC4),
    StickerSlot.coral: Color(0xFFF4836B),
    StickerSlot.teal: Color(0xFF4EC9BD),
    StickerSlot.leaf: Color(0xFF7FC96B),
    StickerSlot.sun: Color(0xFFF5C84C),
  };

  static Color of(StickerSlot slot) => switch (slot) {
    StickerSlot.sky => colors[StickerSlot.sky]!,
    StickerSlot.lavender => colors[StickerSlot.lavender]!,
    StickerSlot.pink => colors[StickerSlot.pink]!,
    StickerSlot.coral => colors[StickerSlot.coral]!,
    StickerSlot.teal => colors[StickerSlot.teal]!,
    StickerSlot.leaf => colors[StickerSlot.leaf]!,
    StickerSlot.sun => colors[StickerSlot.sun]!,
  };
}
