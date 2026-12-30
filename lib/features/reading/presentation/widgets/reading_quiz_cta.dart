import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class ReadingQuizCta extends StatefulWidget {
  const ReadingQuizCta({
    required this.caption,
    required this.onPressed,
    super.key,
  });

  final String caption;

  final VoidCallback? onPressed;

  static const EdgeInsets margin = EdgeInsets.fromLTRB(18, 0, 18, 10);

  static const EdgeInsets padding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 13,
  );

  static const double radius = 16;

  static const double rimAlpha = 0.45;

  static const double fillAlpha = 0.07;

  static const double hoverFillAlpha = 0.14;

  static const double hoverRimAlpha = 0.7;

  static const double fontSize = 10.5;

  static const double letterSpacing = 1.68;

  static const double fontSizeArabic = 12;

  static const double pressedScale = 0.98;

  static const double chevronSize = 10.5;

  @override
  State<ReadingQuizCta> createState() => _ReadingQuizCtaState();
}

class _ReadingQuizCtaState extends State<ReadingQuizCta> {
  final ValueNotifier<bool> _pressed = ValueNotifier<bool>(false);

  final ValueNotifier<bool> _hovered = ValueNotifier<bool>(false);

  late final Listenable _feedback = Listenable.merge(<Listenable>[
    _hovered,
    _pressed,
  ]);

  @override
  void dispose() {
    _hovered.dispose();
    _pressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final bool enabled = widget.onPressed != null;

    final bool still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Padding(
      padding: ReadingQuizCta.margin,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: widget.caption,
        excludeSemantics: true,
        child: MouseRegion(
          cursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: enabled ? (_) => _hovered.value = true : null,
          onExit: enabled ? (_) => _hovered.value = false : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            onTapDown: enabled ? (_) => _pressed.value = true : null,
            onTapUp: enabled ? (_) => _pressed.value = false : null,
            onTapCancel: enabled ? () => _pressed.value = false : null,
            child: ListenableBuilder(
              listenable: _feedback,
              builder: (BuildContext context, Widget? child) => AnimatedScale(
                scale: _pressed.value ? ReadingQuizCta.pressedScale : 1,
                duration: still ? Duration.zero : EvaMotion.fast,
                curve: EvaMotion.interactiveCurve,
                child: Container(
                  padding: ReadingQuizCta.padding,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(ReadingQuizCta.radius),
                    ),

                    color: colors.ember.withValues(
                      alpha: _hovered.value && enabled
                          ? ReadingQuizCta.hoverFillAlpha
                          : ReadingQuizCta.fillAlpha,
                    ),
                    border: Border.all(
                      color: colors.ember.withValues(
                        alpha: _hovered.value && enabled
                            ? ReadingQuizCta.hoverRimAlpha
                            : ReadingQuizCta.rimAlpha,
                      ),
                    ),
                  ),
                  child: _face(context, colors),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _face(BuildContext context, EvaColors colors) {
    final TextDirection direction = Directionality.of(context);
    final bool rtl = direction == TextDirection.rtl;

    return Row(
      children: <Widget>[
        Flexible(
          child: Text(
            widget.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: arabicAware(
              rtl
                  ? EvaTypography.textTheme(colors).bodySmall!.copyWith(
                      fontSize: ReadingQuizCta.fontSizeArabic,
                      letterSpacing: 0,
                      color: colors.ember,
                    )
                  : EvaTypography.monoCaps(colors).copyWith(
                      fontSize: ReadingQuizCta.fontSize,
                      letterSpacing: ReadingQuizCta.letterSpacing,
                      color: colors.ember,
                    ),
              direction,
            ),
          ),
        ),
        const SizedBox(width: EvaSpacing.sm),
        Text(
          '▸',
          style: EvaTypography.textTheme(colors).bodySmall!.copyWith(
            fontFamily: EvaTypography.monoFamily,
            fontSize: ReadingQuizCta.chevronSize,
            color: colors.ember,
          ),
        ),
      ],
    );
  }
}
