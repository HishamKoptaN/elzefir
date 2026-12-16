import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

FloatingActionButtonThemeData fabTheme({
  required ColorScheme colorScheme,
  required TextTheme textTheme,
}) {
  return FloatingActionButtonThemeData(
    backgroundColor: colorScheme.primary,
    foregroundColor: colorScheme.onPrimary,
    splashColor: colorScheme.primary.withValues(alpha: 0.12),
    focusColor: colorScheme.primary.withValues(alpha: 0.24),
    hoverColor: colorScheme.primary.withValues(alpha: 0.08),
    elevation: 6,
    focusElevation: 8,
    hoverElevation: 10,
    disabledElevation: 0,
    highlightElevation: 12,
    extendedIconLabelSpacing: 12.w,
    extendedPadding: EdgeInsets.symmetric(horizontal: 20.w),
    extendedTextStyle: textTheme.labelLarge?.copyWith(
      color: colorScheme.onPrimary,
      fontWeight: FontWeight.w600,
    ),
    sizeConstraints: BoxConstraints.tightFor(
      width: 56.w,
      height: 56.w,
    ),
  );
}
