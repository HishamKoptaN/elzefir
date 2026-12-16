import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/utils/extensions/theme_ext.dart';
import 'reviews_data.dart';

/// بطاقة رأي واحد بهوية Stitch: كريمي فاتح، حد ذهبي، اسم العميل أسفل الاقتباس.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

  final CustomerReview review;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.brandSand,
        border: Border.all(color: colors.brandGold.withValues(alpha: 0.35)),
        borderRadius: .circular(18.r),
      ),
      child: Padding(
        padding: .symmetric(horizontal: 14.w, vertical: 12.h),
        child: Column(
          crossAxisAlignment: .stretch,
          spacing: 8.h,
          children: [
            FaIcon(
              FontAwesomeIcons.quoteLeft,
              size: 14.r,
              color: colors.brandGoldHover,
            ),
            Text(
              review.quote,
              style: context.textTheme.bodyMedium?.copyWith(
                color: colors.brandNavyDeep,
                height: 1.6,
              ),
            ),
            Text(
              review.name,
              textAlign: .end,
              style: context.textTheme.labelSmall?.copyWith(
                color: colors.brandNavy,
                fontWeight: .w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
