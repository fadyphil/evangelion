import 'package:evangelion/core/design_system/theme/eva_theme.dart';
import 'package:evangelion/core/design_system/tokens/eva_colors.dart';
import 'package:material_ui/material_ui.dart';

abstract final class EvaThemeLight {
  static final ThemeData theme = EvaTheme.build(const EvaColors.light());
}
