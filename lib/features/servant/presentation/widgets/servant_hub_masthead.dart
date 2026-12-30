import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class ServantHubMasthead extends StatelessWidget {
  const ServantHubMasthead({
    required this.title,
    required this.roleLabel,
    required this.dayLabel,
    super.key,
  });

  final String title;

  final String roleLabel;

  final String dayLabel;

  static const double placeGap = EvaSpacing.xs;

  static const double standingGap = 2;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title,
          style: arabicAware(
            text.headlineSmall!.copyWith(
              fontFamily: EvaTypography.scriptureFamily,
              fontWeight: FontWeight.w500,
              color: colors.ink,
            ),
            direction,
          ),
        ),
        const SizedBox(height: placeGap),
        Text(
          roleLabel,
          style: arabicAware(
            text.titleSmall!.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.emberInk,
            ),
            direction,
          ),
        ),
        const SizedBox(height: standingGap),
        Text(
          dayLabel,
          style: arabicAware(
            text.bodyMedium!,
            direction,
          ).copyWith(color: colors.ink2),
        ),
      ],
    );
  }
}
