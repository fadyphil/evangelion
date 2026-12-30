import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class JourneyOrb extends StatelessWidget {
  const JourneyOrb({
    required this.monogram,
    required this.semanticLabel,
    super.key,
  });

  final String monogram;

  final String semanticLabel;

  static const double size = 74;

  static const double gapAbove = 10;

  static const double gapBelow = 12;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: gapAbove, bottom: gapBelow),
    child: SealMonogram(
      size: size,
      letter: monogram,
      semanticLabel: semanticLabel,
    ),
  );
}
