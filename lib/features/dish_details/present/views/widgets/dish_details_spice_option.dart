import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../dish_details_view.dart';

/// خيار مستوى الشطة داخل صفحة تفاصيل الطبق.
mixin DishDetailsSpiceOption on State<DishDetailsView> {
  String get selectedSpicy;
  set selectedSpicy(String value);

  Widget buildSpiceOption(
    BuildContext context,
    String value,
    String title,
    String subtitle,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isSelected = selectedSpicy == value;

    return GestureDetector(
      onTap: () => setState(() => selectedSpicy = value),
      child: Container(
        padding: EdgeInsets.all(10.r),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.surfaceContainerLow
              : colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary.withValues(alpha: 0.4)
                : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? colorScheme.primary : colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              subtitle,
              style: textTheme.labelSmall?.copyWith(
                fontSize: 9.sp,
                color: colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
