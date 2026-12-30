import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class WorkshopRestoreToast extends StatelessWidget {
  const WorkshopRestoreToast({required this.message, super.key});

  final String message;

  static const double trackingEm = 0.12;

  @override
  Widget build(BuildContext context) => EvaToast(
    message: message,

    fontFamilyFallback: const <String>[EvaTypography.uiFamily],
  );
}
