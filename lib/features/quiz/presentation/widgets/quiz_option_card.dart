import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/core/domain/entities/reading_language.dart';
import 'package:material_ui/material_ui.dart';

enum QuizOptionState { idle, selected, correct, incorrect }

class QuizOptionCard extends StatefulWidget {
  const QuizOptionCard({
    required this.letter,
    required this.text,
    required this.state,
    required this.semanticLabel,
    required this.language,
    this.onTap,
    this.enabled = true,
    super.key,
  });

  final String letter;

  final String text;

  final QuizOptionState state;

  final String semanticLabel;

  final ReadingLanguage language;

  final VoidCallback? onTap;

  final bool enabled;

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 16,
  );

  static const double radius = EvaRadii.card;

  static const double gap = 14;

  static const double badgeSize = 26;

  static const double borderWidth = 1;

  static const double badgeFontSize = 10;

  static const double labelFontSize = 15;

  static const FontWeight labelWeight = FontWeight.w500;

  static const double wrongOpacity = 0.62;

  static const double correctBorderAlpha = 0.75;
  static const double correctFillAlpha = 0.10;

  static const double wrongBorderAlpha = 0.6;
  static const double wrongFillAlpha = 0.07;

  static const double selectedFillAlpha = 0.09;

  static const double verdictGlyphSize = EvaSpacing.xxl;

  static IconData? verdictGlyphFor(QuizOptionState state) => switch (state) {
    QuizOptionState.correct => Icons.check_circle_outline,
    QuizOptionState.incorrect => Icons.cancel_outlined,
    QuizOptionState.idle || QuizOptionState.selected => null,
  };

  static Color? accentFor(QuizOptionState state, EvaColors colors) =>
      switch (state) {
        QuizOptionState.idle => null,
        QuizOptionState.selected => colors.ember,
        QuizOptionState.correct => colors.ok,
        QuizOptionState.incorrect => colors.err,
      };

  static Color letterInkFor(
    QuizOptionState state,
    EvaColors colors,
    Brightness brightness,
  ) => switch (state) {
    QuizOptionState.correct ||
    QuizOptionState.incorrect => onGradedAccent(colors, brightness),
    QuizOptionState.idle || QuizOptionState.selected => colors.ink2,
  };

  static Color onGradedAccent(EvaColors colors, Brightness brightness) =>
      brightness == Brightness.dark ? colors.canvas : colors.onEmber;

  static bool isGraded(QuizOptionState state) =>
      state == QuizOptionState.correct || state == QuizOptionState.incorrect;

  static List<Offset> goldFleckOffsetsFor(double cardWidth) => <Offset>[
    const Offset(-10, 12),
    const Offset(-15, 36),
    Offset(cardWidth + 6, 8),
    Offset(cardWidth + 12, 30),
  ];

  static const double entranceOffset = 16;

  @override
  State<QuizOptionCard> createState() => _QuizOptionCardState();

  static TextStyle optionStyleFor(
    BuildContext context,
    ReadingLanguage language,
  ) {
    final TextStyle base = Theme.of(context).textTheme.bodyLarge!.copyWith(
      fontSize: QuizOptionCard.labelFontSize,
      fontWeight: QuizOptionCard.labelWeight,
      color: context.colors.ink,
    );
    return base.copyWith(
      fontFamily: switch (language) {
        ReadingLanguage.english => EvaTypography.uiFamily,
        ReadingLanguage.arabic => EvaTypography.arabicFamily,
      },
    );
  }
}

class _QuizOptionCardState extends State<QuizOptionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: EvaShake.duration,
  );

  final EvaShake _shakeCurve = const EvaShake();

  @override
  void didUpdateWidget(QuizOptionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool wasWrong = oldWidget.state == QuizOptionState.incorrect;
    final bool isWrong = widget.state == QuizOptionState.incorrect;
    if (isWrong && !wasWrong) _playShake();
    if (!isWrong && _shake.isAnimating) _shake.stop();
  }

  void _playShake() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _shake
      ..reset()
      ..forward();
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final Color? accent = QuizOptionCard.accentFor(widget.state, colors);
    final bool interactive = widget.enabled && widget.onTap != null;

    final Widget surface = Opacity(
      opacity: widget.state == QuizOptionState.incorrect
          ? QuizOptionCard.wrongOpacity
          : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: switch (widget.state) {
            QuizOptionState.idle => colors.glassFill,
            QuizOptionState.selected => accent!.withValues(
              alpha: QuizOptionCard.selectedFillAlpha,
            ),
            QuizOptionState.correct => accent!.withValues(
              alpha: QuizOptionCard.correctFillAlpha,
            ),
            QuizOptionState.incorrect => accent!.withValues(
              alpha: QuizOptionCard.wrongFillAlpha,
            ),
          },
          borderRadius: BorderRadius.circular(QuizOptionCard.radius),
          border: Border.all(
            color: switch (widget.state) {
              QuizOptionState.idle => colors.glassBorder,
              QuizOptionState.selected => accent!,
              QuizOptionState.correct => accent!.withValues(
                alpha: QuizOptionCard.correctBorderAlpha,
              ),
              QuizOptionState.incorrect => accent!.withValues(
                alpha: QuizOptionCard.wrongBorderAlpha,
              ),
            },
          ),
        ),
        child: Padding(
          padding: QuizOptionCard.padding,
          child: Row(
            children: <Widget>[
              _Badge(
                letter: widget.letter,
                state: widget.state,
                accent: accent,
                colors: colors,
                brightness: Theme.of(context).brightness,
              ),
              const SizedBox(width: QuizOptionCard.gap),
              Expanded(
                child: Text(
                  widget.text,

                  style: QuizOptionCard.optionStyleFor(
                    context,
                    widget.language,
                  ),
                ),
              ),

              if (QuizOptionCard.verdictGlyphFor(widget.state)
                  case final IconData glyph) ...<Widget>[
                const SizedBox(width: QuizOptionCard.gap),
                Icon(
                  glyph,
                  size: QuizOptionCard.verdictGlyphSize,
                  color: accent,
                ),
              ],
            ],
          ),
        ),
      ),
    );

    final Widget decorated = widget.state == QuizOptionState.correct
        ? Stack(
            clipBehavior: Clip.none,
            fit: StackFit.passthrough,
            children: <Widget>[
              surface,

              Positioned.fill(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) =>
                      GoldFlecks(
                        offsets: QuizOptionCard.goldFleckOffsetsFor(
                          constraints.maxWidth,
                        ),
                      ),
                ),
              ),
            ],
          )
        : surface;

    final Widget shaken = AnimatedBuilder(
      animation: _shake,
      builder: (BuildContext context, Widget? child) => Transform.translate(
        offset: Offset(_shakeCurve.transform(_shake.value), 0),
        child: child,
      ),
      child: decorated,
    );

    final Widget pressable = interactive
        ? EvaFocusRing(
            radius: QuizOptionCard.radius,

            child: EvaInk(
              onPressed: widget.onTap,
              borderRadius: BorderRadius.circular(QuizOptionCard.radius),
              child: shaken,
            ),
          )
        : shaken;

    final Widget arriving = EvaAnimate(
      effects: MotionMoment.achievement.entrance(
        const Offset(0, QuizOptionCard.entranceOffset),
      ),
      trigger: widget.text,
      child: pressable,
    );

    return Semantics(
      button: true,
      enabled: widget.enabled,
      label: widget.semanticLabel,

      excludeSemantics: true,
      onTap: interactive ? widget.onTap : null,
      child: arriving,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.letter,
    required this.state,
    required this.accent,
    required this.colors,
    required this.brightness,
  });

  final String letter;
  final QuizOptionState state;
  final Color? accent;
  final EvaColors colors;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) {
    final bool filled = state == QuizOptionState.correct;
    return Container(
      width: QuizOptionCard.badgeSize,
      height: QuizOptionCard.badgeSize,
      decoration: BoxDecoration(
        color: filled ? accent! : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: switch (state) {
            QuizOptionState.idle ||
            QuizOptionState.selected => colors.glassBorder,

            QuizOptionState.incorrect => accent!,

            QuizOptionState.correct => accent!,
          },
        ),
      ),
      child: Center(
        child: Text(
          letter,

          style: EvaTypography.monoCaps(colors).copyWith(
            fontSize: QuizOptionCard.badgeFontSize,
            color: QuizOptionCard.letterInkFor(state, colors, brightness),
          ),
        ),
      ),
    );
  }
}
