import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

/// كارت إعلان تطبيق الزبائن القادم على متجر بلاي.
class GooglePlayComingSoonCard extends StatelessWidget {
  const GooglePlayComingSoonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Container(
      width: double.infinity,
      padding: .all(18.r),
      decoration: BoxDecoration(
        color: colors.brandGold.withValues(alpha: 0.1),
        borderRadius: .circular(20.r),
        border: .all(color: colors.brandGold.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: colors.brandGold.withValues(alpha: 0.15),
              borderRadius: .circular(14.r),
            ),
            child: FaIcon(
              FontAwesomeIcons.googlePlay,
              color: colors.brandGold,
              size: 24.sp,
            ),
          ),
          Gap(14.w),
          Expanded(
            child: Text(
              'قريباً تطبيق أسماك الزفر على متجر بلاي',
              style: context.textTheme.titleMedium?.copyWith(
                color: colors.onPrimary,
                fontWeight: .w800,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
