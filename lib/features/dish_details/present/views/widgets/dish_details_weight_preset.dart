import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../dish_details_view.dart';

/// زر اختيار وزن جاهز داخل صفحة تفاصيل الطبق.
mixin DishDetailsWeightPreset on State<DishDetailsView> {
  double get currentWeight;
  set currentWeight(double value);

  Widget buildWeightPresetButton(
    BuildContext context,
    double weight,
    String label,
    String sublabel,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isSelected = currentWeight == weight;

    return GestureDetector(
      onTap: () {
        setState(() {
          currentWeight = weight;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 4.w),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? colorScheme.onPrimary
                    : colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              sublabel,
              style: textTheme.labelSmall?.copyWith(
                fontSize: 9.sp,
                color: isSelected
                    ? colorScheme.onPrimary.withValues(alpha: 0.8)
                    : colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
