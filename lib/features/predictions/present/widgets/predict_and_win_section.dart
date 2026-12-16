import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions/theme_ext.dart';
import '../../../home/present/widgets/restaurant_info_builder.dart';
import '../../domain/entities/predict_and_win_match.dart';
import 'prediction_form.dart';

/// قسم «توقع واكسب» في الصفحة الرئيسية، ويظهر فقط عند تفعيله من الداشبورد.
class PredictAndWinSection extends StatelessWidget {
  const PredictAndWinSection({super.key});

  @override
  Widget build(BuildContext context) {
    return RestaurantInfoBuilder(
      builder: (context, info) {
        final enabled =
            info.text('predict_and_win_enabled', 'false').toLowerCase() ==
            'true';
        final matches = parsePredictAndWinMatches(
          info.text('predict_and_win_matches_json', '[]'),
        );
        if (!enabled || matches.isEmpty) return const SizedBox.shrink();

        final colors = context.colorScheme;
        return Container(
          padding: .all(16.r),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: .circular(20.r),
            border: .all(
              color: colors.brandGold.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: .stretch,
            spacing: 10.h,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.emoji_events_rounded,
                    color: colors.brandGoldHover,
                  ),
                  Gap(8.w),
                  Expanded(
                    child: Text(
                      info.text('predict_and_win_title', 'توقع واكسب'),
                      style: context.textTheme.headlineSmall?.copyWith(
                        color: colors.brandNavyDeep,
                        fontWeight: .w800,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                info.text(
                  'predict_and_win_description',
                  'توقع نتائج المباريات وادخل السحب على الجائزة.',
                ),
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (info.text('predict_and_win_prize', '').isNotEmpty)
                Container(
                  padding: .symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: colors.brandGold.withValues(alpha: 0.15),
                    borderRadius: .circular(999),
                  ),
                  child: Text(
                    'الجائزة: ${info.text('predict_and_win_prize', '')}',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: colors.brandNavyDeep,
                      fontWeight: .w700,
                    ),
                  ),
                ),
              PredictionForm(matches: matches),
            ],
          ),
        );
      },
    );
  }
}
