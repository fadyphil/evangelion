import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/arabic_digits.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:evangelion/features/reading/domain/reading_focus.dart';
import 'package:material_ui/material_ui.dart';

class VerseLine extends StatelessWidget {
  const VerseLine({
    required this.number,
    required this.text,
    required this.paint,
    required this.language,
    this.resume = false,
    super.key,
  });

  final int number;

  final String text;

  /// The arm [text] belongs to. This — not the ambient app direction —
  /// decides the face, the paragraph direction and the numerals: the
  /// reading dial chooses the corpus arm without moving the app locale,
  /// so the two disagree exactly when the dial has been used.
  final ReadingLanguage language;

  final VersePaint paint;

  final bool resume;

  static const double verseSize = 20;

  static const double verseSizeArabic = 23;

  static const double verseHeight = 1.7;

  static const double verseHeightArabic = 2.1;

  static const double verseGap = 14;

  static const double numeralSize = 9.5;

  static const double numeralSpacing = 2;

  static const double entranceOffset = 10;

  static const Duration entranceDuration = Duration(milliseconds: 320);

  static const Curve entranceCurve = EvaMotion.interactiveCurve;

  static const double selectedGlowBlur = 26;

  static const double selectedGlowAlpha = 0.28;

  static const FontWeight selectedWeight = FontWeight.w500;

  static const FontWeight bodyWeight = FontWeight.w400;

  static const double glowInsetVertical = 8;

  static const double glowInsetHorizontal = 14;

  static const double glowRadius = 14;

  static const double glowAlpha = 0.10;

  static const double glowFalloff = 0.7;

  static const double resumeBarWidth = 3;

  static const double resumePadding = 12;

  static const double resumeRadius = 4;

  static const double dropCapSize = 56;

  bool dropCapAppliesFor(TextDirection textDirection) =>
      number == 1 && textDirection == TextDirection.ltr;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    final bool arabic = language == ReadingLanguage.arabic;
    final TextDirection textDirection = arabic
        ? TextDirection.rtl
        : TextDirection.ltr;

    final TextStyle bodyStyle = _bodyStyle(colors, textDirection);
    final bool selected = paint == VersePaint.hot;

    final Widget paragraph = _HotGlow(
      painted: selected,
      child: RichText(
        textDirection: textDirection,
        textScaler: MediaQuery.textScalerOf(context),
        text: TextSpan(
          style: bodyStyle,
          children: <InlineSpan>[
            if (dropCapAppliesFor(textDirection))
              PassageDropCap(
                letter: text.isEmpty ? '' : text.characters.first,
                color: colors.ember,
                fontSize: dropCapSize,
              ).span(bodyStyle),

            TextSpan(
              text: '${arabic ? arabicIndicDigits(number) : '$number'} ',
              style: _numeralStyle(colors, textDirection),
            ),
            TextSpan(text: text),
          ],
        ),
      ),
    );

    return _Reveal(
      revealed: paint != VersePaint.out,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          bottom: verseGap,

          start: resume ? resumePadding : 0,
        ),
        child: resume
            ? DecoratedBox(
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    start: BorderSide(
                      color: colors.ember,
                      width: resumeBarWidth,
                    ),
                  ),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(resumeRadius),
                  ),
                ),
                child: paragraph,
              )
            : paragraph,
      ),
    );
  }

  TextStyle _bodyStyle(EvaColors colors, TextDirection textDirection) {
    final bool selected = paint == VersePaint.hot;

    return EvaTypography.textTheme(colors).bodyLarge!.copyWith(
      fontFamily: textDirection == TextDirection.rtl
          ? EvaTypography.arabicFamily
          : EvaTypography.scriptureFamily,
      fontSize: textDirection == TextDirection.rtl
          ? verseSizeArabic
          : verseSize,
      height: textDirection == TextDirection.rtl
          ? verseHeightArabic
          : verseHeight,
      fontWeight: selected ? selectedWeight : bodyWeight,
      color: selected ? colors.ink : colors.ink2,
      shadows: selected
          ? <Shadow>[
              Shadow(
                color: colors.ember.withValues(alpha: selectedGlowAlpha),
                blurRadius: selectedGlowBlur,
              ),
            ]
          : null,
    );
  }

  TextStyle _numeralStyle(EvaColors colors, TextDirection textDirection) =>
      arabicAware(
        EvaTypography.textTheme(colors).bodyLarge!.copyWith(
          fontFamily: EvaTypography.monoFamily,
          fontStyle: FontStyle.normal,
          fontSize: numeralSize,
          fontWeight: FontWeight.w400,
          color: paint == VersePaint.hot ? colors.ember : colors.ink3,
          letterSpacing: numeralSpacing,
          height: 1,
        ),
        textDirection,
      );
}

class _Reveal extends StatefulWidget {
  const _Reveal({required this.revealed, required this.child});

  final bool revealed;
  final Widget child;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: VerseLine.entranceDuration,
    value: widget.revealed ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Reveal oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.revealed && !oldWidget.revealed) {
      _controller.forward();
    } else if (!widget.revealed && oldWidget.revealed) {
      // **And back out.** A one-way reveal left a verse painted forever once
      // it had appeared, whatever `paint` later said — which is how an
      // unrevealed row could sit at full opacity in one reuse and at zero in
      // a fresh mount, depending on element history rather than on the paint.
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (BuildContext context, Widget? child) {
      final double t = _controller.value;
      return Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, VerseLine.entranceOffset * (1 - t)),
          child: child,
        ),
      );
    },
  );
}

class _HotGlow extends StatelessWidget {
  const _HotGlow({required this.painted, required this.child});

  final bool painted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!painted) return child;
    return CustomPaint(
      painter: _GlowPainter(color: context.colors.ember),

      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: VerseLine.glowInsetVertical,
          horizontal: VerseLine.glowInsetHorizontal,
        ),
        child: child,
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  const _GlowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect,
        const Radius.circular(VerseLine.glowRadius),
      ),
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            color.withValues(alpha: VerseLine.glowAlpha),
            color.withValues(alpha: 0),
          ],
          stops: const <double>[0, VerseLine.glowFalloff],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter oldDelegate) => oldDelegate.color != color;
}
