import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/extensions/theme_ext.dart';
import '../../../domain/entities/restaurant_info_entity.dart';
import '../site_text/site_text.dart';
import 'review_card.dart';
import 'reviews_data.dart';

/// قسم آراء العملاء؛ يقرأ النصوص من `settings/general` ويقع قبل التواصل.
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key, required this.info});

  final RestaurantInfoEntity info;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final reviews = parseReviews(info.raw['reviews_items_json']);
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        SiteText(
          'reviews_title',
          'آراء عملائنا',
          style: context.textTheme.headlineSmall?.copyWith(
            color: colors.brandNavyDeep,
            fontWeight: .w800,
          ),
          textAlign: .center,
        ),
        SizedBox(height: 4.h),
        Container(
          width: 48.w,
          height: 3.h,
          decoration: BoxDecoration(
            color: colors.brandGold,
            borderRadius: .circular(3.r),
          ),
        ),
        SizedBox(height: 12.h),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > 700 ? 3 : 1;
            return Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: [
                for (final review in reviews)
                  SizedBox(
                    width: (constraints.maxWidth - 10.w * (columns - 1)) /
                        columns,
                    child: ReviewCard(review: review),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
