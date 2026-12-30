library;

import 'package:evangelion/core/design_system/barrel.dart';
import 'package:evangelion/features/settings/presentation/workshop_logic.dart';
import 'package:material_ui/material_ui.dart';

class WorkshopToggleRow extends StatelessWidget {
  const WorkshopToggleRow({
    required this.title,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String title;

  final bool value;

  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SettingsTile(
    title: title,
    trailing: EvaToggle(
      value: value,
      onChanged: onChanged,

      labels: EvaToggleLabels(on: title, off: title),
    ),
  );
}

class WorkshopSliderRow extends StatelessWidget {
  const WorkshopSliderRow({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.after,
    super.key,
  });

  final String title;

  final int value;

  final int min;

  final int max;

  final ValueChanged<int> onChanged;

  final int step;

  final Widget? after;

  @override
  Widget build(BuildContext context) {
    final Widget slider = EvaRangeSlider(
      value: value,
      min: min,
      max: max,
      step: step,
      onChanged: onChanged,
      semanticLabel: title,
    );
    final Widget? trailing = after;
    if (trailing == null) {
      return SettingsTile(title: title, trailing: slider);
    }
    return SettingsTile(
      title: title,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[slider, const SizedBox(width: 8), trailing],
      ),
    );
  }
}

class WorkshopValueRow extends StatelessWidget {
  const WorkshopValueRow({required this.title, required this.value, super.key});

  final String title;

  final String value;

  @override
  Widget build(BuildContext context) => SettingsTile(
    title: title,
    trailing: Semantics(
      container: true,
      label: '$title: $value',
      excludeSemantics: true,
      child: Text(value, style: _arValueStyle(context)),
    ),
  );
}

class WorkshopRestoreRow extends StatelessWidget {
  const WorkshopRestoreRow({
    required this.title,
    required this.onTap,
    super.key,
  });

  final String title;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextDirection direction = Directionality.of(context);
    final Text arrow = Text(kRestoreGlyph, style: _arValueStyle(context));

    return SettingsTile(
      title: title,
      onTap: onTap,
      trailing: direction == TextDirection.rtl
          ? Transform(
              transform: Matrix4.identity()..scaleByDouble(-1.0, 1.0, 1.0, 1.0),
              child: arrow,
            )
          : arrow,
    );
  }
}

TextStyle _arValueStyle(BuildContext context) {
  final EvaColors colors = context.colors;
  return arabicAware(
    EvaTypography.monoCaps(colors).copyWith(
      fontSize: 11,
      letterSpacing: 0,
      color: colors.ink2,
      fontFamilyFallback: const <String>[EvaTypography.uiFamily],
    ),
    Directionality.of(context),
  );
}
