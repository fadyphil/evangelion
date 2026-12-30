import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({required this.label, required this.children, super.key});

  final String label;

  final List<Widget> children;

  static const double rowGap = 10;

  static const double topGap = 20;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: topGap),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        EvaSectionHeader(label: label),
        for (int i = 0; i < children.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: rowGap),
          children[i],
        ],
      ],
    ),
  );
}
