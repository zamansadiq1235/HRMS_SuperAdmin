import 'package:flutter/material.dart';

/// Single source of truth for the app's visual identity. Change the seed
/// color or typography here and it propagates everywhere — no theme values
/// should be hardcoded in individual screens.
class AppTheme {
  AppTheme._();

  static const Color seedColor = Color(0xFF3B5BFD);
  static const double borderRadius = 12;

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(borderRadius)),
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide.none,
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedIconTheme: IconThemeData(color: colorScheme.primary),
        selectedLabelTextStyle: TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Semantic status colors reused across Employees, Assets, Tasks, Expenses,
/// so "green means good / orange means pending / grey means neutral" stays
/// consistent everywhere instead of being redefined per screen.
class StatusColors {
  StatusColors._();

  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFEF6C00);
  static const Color info = Color(0xFF1565C0);
  static const Color neutral = Color(0xFF757575);
  static const Color danger = Color(0xFFC62828);

  static Color forStatus(String status) {
    switch (status) {
      case 'active':
      case 'done':
      case 'available':
      case 'approved':
      case 'reimbursed':
      case 'present':
        return success;
      case 'invited':
      case 'in_progress':
      case 'pending':
      case 'under_repair':
        return warning;
      case 'assigned':
        return info;
      case 'rejected':
      case 'terminated':
      case 'retired':
        return danger;
      default:
        return neutral;
    }
  }
}