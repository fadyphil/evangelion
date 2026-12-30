import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class TextLink extends StatelessWidget {
  const TextLink({
    required this.label,
    this.onPressed,
    this.color,
    this.chevron = false,
    super.key,
  });

  final String label;

  final VoidCallback? onPressed;

  final Color? color;

  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final Color ink = color ?? colors.ink;
    final bool enabled = onPressed != null;

    final Widget body = Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: arabicAware(
              Theme.of(context).textTheme.labelLarge!,
              Directionality.of(context),
            ).copyWith(color: ink, fontWeight: FontWeight.w600),
          ),
        ),
        if (chevron)
          Padding(
            padding: const EdgeInsets.only(left: EvaSpacing.xs),
            child: Icon(
              Icons.chevron_right,
              size: EvaSpacing.lg,
              color: colors.emberInk,
            ),
          ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,

      excludeSemantics: true,

      onTap: enabled ? onPressed : null,
      child: EvaFocusRing(
        enabled: enabled,
        radius: EvaSpacing.xs,
        child: EvaInk(
          onPressed: onPressed,
          borderRadius: BorderRadius.circular(EvaSpacing.xs),
          child: body,
        ),
      ),
    );
  }
}
