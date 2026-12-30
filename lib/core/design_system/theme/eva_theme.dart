import 'package:evangelion/core/design_system/tokens/eva_colors.dart';
import 'package:evangelion/core/design_system/tokens/eva_elevations.dart';
import 'package:evangelion/core/design_system/tokens/eva_radii.dart';
import 'package:evangelion/core/design_system/tokens/eva_typography.dart';
import 'package:material_ui/material_ui.dart';

abstract final class EvaTheme {
  static ThemeData build(EvaColors colors) {
    final TextTheme textTheme = EvaTypography.textTheme(colors);

    return ThemeData(
      colorScheme: _colorScheme(colors),

      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      cardColor: colors.surface,

      dividerColor: colors.line,
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: 1.0,
        space: 1.0,
      ),

      disabledColor: colors.ink3,

      focusColor: colors.ember.withValues(alpha: 0.40),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      iconTheme: IconThemeData(color: colors.ink2),
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
        elevation: EvaElevations.appBar,
        scrolledUnderElevation: EvaElevations.appBar,
        surfaceTintColor: colors.surface,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: EvaElevations.card,

        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(EvaRadii.card)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        elevation: EvaElevations.dialog,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(EvaRadii.glassForm)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.raised,
        elevation: EvaElevations.snackBar,
        contentTextStyle: textTheme.bodyMedium,
        actionTextColor: colors.ember,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(EvaRadii.card)),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        elevation: EvaElevations.bottomSheet,
        modalElevation: EvaElevations.none,

        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(EvaRadii.heroPanel),
          ),
        ),
      ),
      drawerTheme: const DrawerThemeData(elevation: EvaElevations.none),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        elevation: EvaElevations.none,
      ),
      bottomAppBarTheme: const BottomAppBarThemeData(
        elevation: EvaElevations.none,
      ),
      navigationDrawerTheme: const NavigationDrawerThemeData(
        elevation: EvaElevations.none,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        elevation: EvaElevations.none,
      ),
      popupMenuTheme: const PopupMenuThemeData(elevation: EvaElevations.none),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: EvaElevations.floatingActionButton,
        focusElevation: EvaElevations.floatingActionButton,
        hoverElevation: EvaElevations.floatingActionButton,
        highlightElevation: EvaElevations.floatingActionButton,
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }

  static ColorScheme _colorScheme(EvaColors colors) => ColorScheme(
    brightness: _brightnessOf(colors),

    primary: colors.ember,
    onPrimary: colors.onEmber,
    primaryContainer: colors.emberDeep,
    onPrimaryContainer: colors.onEmber,

    secondary: colors.emberDeep,
    onSecondary: colors.onEmber,

    tertiary: colors.ink2,
    onTertiary: colors.surface,

    error: colors.err,
    onError: colors.onEmber,
    surface: colors.surface,
    onSurface: colors.ink,
    onSurfaceVariant: colors.ink2,
    outline: colors.ink3,

    outlineVariant: colors.line,

    surfaceDim: colors.canvas,
    surfaceContainerLowest: colors.canvas,

    surfaceContainer: colors.surface,
    surfaceContainerHigh: colors.raised,
    surfaceContainerHighest: colors.raised,

    shadow: colors.glassShadow,

    inverseSurface: colors.ink,
    onInverseSurface: colors.surface,
    inversePrimary: colors.ember,

    surfaceTint: colors.surface,
  );

  static Brightness _brightnessOf(EvaColors colors) {
    if (colors.canvas == const EvaColors.dark().canvas) {
      return Brightness.dark;
    }
    if (colors.canvas == const EvaColors.light().canvas) {
      return Brightness.light;
    }
    throw ArgumentError.value(
      colors.canvas,
      'colors',
      'canvas is neither the dark nor the light canvas, so this palette has no '
          'brightness — pass one of EvaColors.dark() / EvaColors.light(), or '
          'derive one from the canvas rather than from a colour alone',
    );
  }
}
