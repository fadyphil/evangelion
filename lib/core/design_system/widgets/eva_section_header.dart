import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

enum EvaSectionHeaderSize { section, title }

class EvaSectionHeader extends StatelessWidget {
  const EvaSectionHeader({
    required this.label,
    this.size = EvaSectionHeaderSize.section,
    this.trailing,
    super.key,
  });

  final String label;

  final EvaSectionHeaderSize size;

  final Widget? trailing;

  static const double sectionSize = 10.5;

  static const double sectionTracking = 0.16;

  static const double bottomGap = EvaSpacing.md + EvaSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    final Text header = Text(
      size == EvaSectionHeaderSize.section ? label.toUpperCase() : label,

      style: arabicAware(switch (size) {
        EvaSectionHeaderSize.section => EvaTypography.monoCaps(colors).copyWith(
          fontSize: sectionSize,
          letterSpacing: Directionality.of(context) == TextDirection.rtl
              ? 0
              : sectionSize * sectionTracking,
          color: colors.emberInk,
          fontWeight: FontWeight.w400,
        ),

        EvaSectionHeaderSize.title =>
          Theme.of(context).textTheme.titleMedium!
              .copyWith(color: colors.ink, fontWeight: FontWeight.w700),
      }, Directionality.of(context)),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );

    final Widget? control = trailing;
    return Padding(
      padding: const EdgeInsets.only(bottom: bottomGap),
      child: control == null
          ? header
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(child: header),
                const SizedBox(width: EvaSpacing.sm),

                Flexible(child: control),
              ],
            ),
    );
  }
}
