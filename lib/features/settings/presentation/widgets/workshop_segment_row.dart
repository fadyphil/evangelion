library;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:material_ui/material_ui.dart';

class WorkshopSegmentRow<T> extends StatelessWidget {
  const WorkshopSegmentRow({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
    this.labelFamilyOf,
    super.key,
  });

  final String title;

  final List<T> values;

  final T selected;

  final String Function(T) labelOf;

  final ValueChanged<T> onChanged;

  final String Function(T value)? labelFamilyOf;

  @override
  Widget build(BuildContext context) => SettingsTile(
    title: title,

    stacked: true,
    trailing: SegmentedControl<T>(
      values: values,
      selected: selected,
      labelOf: labelOf,
      labelFamilyOf: labelFamilyOf,
      semanticLabel: title,

      wide: true,
      onChanged: onChanged,
    ),
  );
}
