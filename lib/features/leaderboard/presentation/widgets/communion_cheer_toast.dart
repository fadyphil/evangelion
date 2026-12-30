import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class CommunionCheerToast extends StatelessWidget {
  const CommunionCheerToast({required this.message, super.key});

  final String message;

  static const double markSize = 12;

  @override
  Widget build(BuildContext context) {
    final EvaColors colors = context.colors;

    return EvaToast(
      message: message,
      leading: FourPointedStar(size: markSize, color: colors.emberInk),
    );
  }
}
