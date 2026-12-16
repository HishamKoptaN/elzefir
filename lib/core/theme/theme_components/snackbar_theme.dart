import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

SnackBarThemeData snackBarTheme({
  required ColorScheme colorScheme,
  required TextTheme textTheme,
}) {
  return SnackBarThemeData(
    backgroundColor: colorScheme.surface,
    contentTextStyle: textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurface,
    ),
    actionTextColor: colorScheme.primary,
    disabledActionTextColor: colorScheme.onSurface.withValues(alpha: 0.38),
    elevation: 6,
    behavior: SnackBarBehavior.floating,
    insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
    showCloseIcon: true,
    closeIconColor: colorScheme.onSurface,
    dismissDirection: DismissDirection.horizontal,
  );
}