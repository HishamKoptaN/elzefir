// في ملف dialog_theme.dart
import 'package:material_ui/material_ui.dart';

DialogThemeData dialogThemeData({
  required ColorScheme colorScheme,
  required TextTheme textTheme,
}) {
  return DialogThemeData(
    backgroundColor: colorScheme.surface,
    elevation: 6,
    shadowColor: colorScheme.shadow,
    surfaceTintColor: colorScheme.surfaceTint,
    titleTextStyle: textTheme.titleLarge?.copyWith(
      color: colorScheme.onSurface,
      fontWeight: FontWeight.bold,
    ),
    contentTextStyle: textTheme.bodyLarge?.copyWith(
      color: colorScheme.onSurface.withValues(alpha: 0.85),
    ),
    insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
    clipBehavior: Clip.antiAlias,
    actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  );
}
