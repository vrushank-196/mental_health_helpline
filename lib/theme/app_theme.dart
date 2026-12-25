import 'package:material_ui/material_ui.dart';

/// Colours and text styles used across the whole app.
///
/// Keeping them in one place means the look stays consistent and is easy
/// to change later.
class AppTheme {
  const AppTheme._();

  /// A calm teal-green seed colour. Material generates a matching palette.
  static const Color seedColour = Color(0xFF2E7D6F);

  static ThemeData light() {
    final ColorScheme colours = ColorScheme.fromSeed(seedColor: seedColour);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colours,
      scaffoldBackgroundColor: colours.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colours.surface,
        foregroundColor: colours.onSurface,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: colours.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colours.surfaceContainerLow,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: colours.surfaceContainer,
        indicatorColor: colours.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}
