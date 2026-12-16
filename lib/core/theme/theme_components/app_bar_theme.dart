import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

AppBarTheme appBarTheme({required ColorScheme colorScheme}) {
  return AppBarTheme(
    backgroundColor: colorScheme.primary,
    foregroundColor: colorScheme.onPrimary,
    elevation: 2,
    scrolledUnderElevation: 4,
    shadowColor: colorScheme.shadow,
    centerTitle: true,
    toolbarHeight: 56.h,
    titleSpacing: 16.w,
    iconTheme: IconThemeData(color: colorScheme.onPrimary),
    actionsIconTheme: IconThemeData(
      color: colorScheme.onPrimary.withValues(alpha: 0.9),
    ),
    titleTextStyle: TextStyle(
      fontSize: 20.sp,
      fontWeight: FontWeight.w600,
      color: colorScheme.onPrimary,
    ),
    systemOverlayStyle: SystemUiOverlayStyle.light,
  );
}
