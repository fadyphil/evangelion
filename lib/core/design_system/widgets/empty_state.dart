import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;

  final String title;

  final String message;

  final Widget? action;

  static const double iconBox = EvaSpacing.huge * 2;

  static const double iconSize = EvaSpacing.xxxl + EvaSpacing.md;

  static const double stackGap = EvaSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;
    final TextDirection direction = Directionality.of(context);
    final Widget? control = action;

    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(EvaSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: iconBox,
                height: iconBox,
                child: Icon(icon, size: iconSize, color: colors.ink2),
              ),
              const SizedBox(height: stackGap),
              Text(
                title,
                textAlign: TextAlign.center,
                style: titleStyle(context),
              ),
              const SizedBox(height: EvaSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,

                style: arabicAware(
                  Theme.of(context).textTheme.bodyMedium!
                      .copyWith(color: colors.ink2),
                  direction,
                ),
              ),
              if (control != null) ...<Widget>[
                const SizedBox(height: EvaSpacing.xl),
                control,
              ],
            ],
          ),
        ),
      ),
    );
  }

  static TextStyle titleStyle(BuildContext context) => arabicAware(
    Theme.of(context).textTheme.headlineMedium!
        .copyWith(color: context.colors.ink),
    Directionality.of(context),
  );
}
