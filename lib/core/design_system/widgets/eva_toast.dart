import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class EvaToast extends StatelessWidget {
  const EvaToast({
    required this.message,
    this.leading,
    this.fontFamilyFallback,
    super.key,
  });

  final String message;

  final Widget? leading;

  final List<String>? fontFamilyFallback;

  static const double leadingGap = 8;

  static const double trackingEm = 0.12;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    final Widget? mark = leading;

    return Semantics(
      liveRegion: true,
      label: message,

      excludeSemantics: true,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: colors.surface.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(99),

            border: Border.all(color: colors.ember.withValues(alpha: 0.5)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors.ink.withValues(alpha: 0.15),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),

          child: mark == null
              ? _message(colors, direction)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    mark,
                    const SizedBox(width: leadingGap),
                    Flexible(child: _message(colors, direction)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _message(EvaColors colors, TextDirection direction) => Text(
    message,
    style: arabicAware(
      EvaTypography.monoCaps(colors).copyWith(
        fontSize: EvaSectionHeader.sectionSize,
        letterSpacing: EvaSectionHeader.sectionSize * EvaToast.trackingEm,
        color: colors.ink,
        fontFamilyFallback: fontFamilyFallback,
      ),
      direction,
    ),
  );
}
