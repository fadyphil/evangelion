import 'dart:math' as math;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class PassageDropCap extends StatelessWidget {
  const PassageDropCap({
    required this.letter,
    this.direction = TextDirection.ltr,
    this.lines = 3,
    this.color,
    this.fontSize,
    super.key,
  });

  final String letter;

  final TextDirection direction;

  final int lines;

  final Color? color;

  final double? fontSize;

  static final List<Shadow> capShadow = <Shadow>[
    Shadow(
      color: const EvaColors.dark().ember.withValues(alpha: capShadowAlpha),
      blurRadius: capShadowBlur,
    ),
  ];

  static const double lineHeight = 1.8;

  static const double capShadowBlur = 26;

  static const double capShadowAlpha = 0.6;

  static const double capHeightRatio = 0.7;

  double fontSizeFor(double bodyFontSize) =>
      lines * lineHeight * bodyFontSize / capHeightRatio;

  TextStyle capStyle(TextStyle bodyStyle) => bodyStyle.copyWith(
    fontFamily: EvaTypography.scriptureFamily,

    fontSize: fontSize ?? fontSizeFor(bodyStyle.fontSize ?? 16),
    fontWeight: FontWeight.w400,
    color: color,

    shadows: capShadow,

    height: 1,
  );

  InlineSpan span(TextStyle bodyStyle) => WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: Text(letter, style: capStyle(bodyStyle), textDirection: direction),
  );

  RichText paragraph({
    required String rest,
    required TextStyle bodyStyle,
    TextScaler textScaler = TextScaler.noScaling,
    TextAlign textAlign = TextAlign.start,
  }) => RichText(
    text: TextSpan(
      children: <InlineSpan>[
        span(bodyStyle),
        TextSpan(text: rest, style: bodyStyle),
      ],
    ),
    textDirection: direction,
    textScaler: textScaler,
    textAlign: textAlign,
  );

  @override
  Widget build(BuildContext context) {
    final TextStyle bodyStyle = DefaultTextStyle.of(context).style;
    return RichText(
      text: TextSpan(children: <InlineSpan>[span(bodyStyle)]),
      textDirection: direction,
    );
  }

  double widthFor(double bodyFontSize) =>
      fontSizeFor(bodyFontSize) * 0.5 * math.max(1, letter.length);
}
