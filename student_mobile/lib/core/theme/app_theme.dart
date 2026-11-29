import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';
import 'button_styles.dart';
import 'card_styles.dart';
import 'input_styles.dart';

/// Single source of truth for light/dark theming.
abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final bool isLight = brightness == Brightness.light;
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.seed,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: AppTypography.textTheme,
      scaffoldBackgroundColor: isLight ? AppColors.backgroundLight : AppColors.backgroundDark,
      cardTheme: AppCardStyles.theme,
      elevatedButtonTheme: AppButtonStyles.elevated,
      outlinedButtonTheme: AppButtonStyles.outlined,
      textButtonTheme: AppButtonStyles.text,
      inputDecorationTheme: AppInputStyles.theme,
      dividerTheme: DividerThemeData(
        color: isLight ? AppColors.outlineLight : AppColors.outlineDark,
        space: 1,
        thickness: 1,
      ),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
