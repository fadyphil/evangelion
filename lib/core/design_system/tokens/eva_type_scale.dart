import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class EvaTypeScale extends StatelessWidget {
  const EvaTypeScale({required this.step, required this.child, super.key});

  final int step;

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: evaScalerFor(clampFontStep(step))),
    child: child,
  );
}
