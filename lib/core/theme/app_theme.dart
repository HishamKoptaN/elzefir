import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF124370),
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'FreeSerif',
      scaffoldBackgroundColor: scheme.surface,
      colorScheme: scheme,
    );
  }

  static ThemeData dark() {
    // مخطط داكن مريح للعين: خلفية داكنة غير سوداء بحتة، نص فاتح، تباين معتدل.
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF124370),
      brightness: Brightness.dark,
    ).copyWith(
      surface: const Color(0xFF1B2430),
      onSurface: const Color(0xFFE8EEF4),
      onPrimary: const Color(0xFFE8EEF4),
      surfaceContainer: const Color(0xFF243041),
      surfaceContainerHighest: const Color(0xFF2C3A4D),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'FreeSerif',
      scaffoldBackgroundColor: const Color(0xFF141B26),
      colorScheme: scheme,
    );
  }
}
