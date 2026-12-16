import 'package:material_ui/material_ui.dart';

BottomSheetThemeData bottomSheetTheme({required ColorScheme colorScheme}) {
  return BottomSheetThemeData(
    backgroundColor: colorScheme.surface,
    modalBackgroundColor: colorScheme.surface,
    elevation: 4,
    modalElevation: 8,
    surfaceTintColor: colorScheme.surfaceTint,
    shadowColor: colorScheme.shadow,
    showDragHandle: true,
    dragHandleColor: colorScheme.outline.withValues(alpha: 0.6),
    dragHandleSize: const Size(40, 4),
    clipBehavior: Clip.antiAliasWithSaveLayer,
    constraints: const BoxConstraints(maxWidth: double.infinity),
  );
}
