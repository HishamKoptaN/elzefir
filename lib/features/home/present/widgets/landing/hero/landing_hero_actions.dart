import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../../core/analytics/analytics_events.dart';
import '../../../../../../core/analytics/analytics_service.dart';
import '../../../../../../core/analytics/consent_service.dart';
import '../../../../../../core/di/dependency_injection.dart';
import '../../../../../../core/utils/extensions/theme_ext.dart';
import '../../../../domain/use_cases/home_use_cases.dart';
import '../../site_text/site_text.dart';

class LandingHeroActions extends StatelessWidget {
  const LandingHeroActions({
    super.key,
    required this.context,
    required this.colors,
    required this.onExplore,
    this.launchUrlFn,
  });

  final BuildContext context;
  final ColorScheme colors;
  final VoidCallback onExplore;
  final Future<bool> Function(Uri, {LaunchMode mode})? launchUrlFn;

  Future<void> _order() async {
    await _logEvent(AnalyticsEvents.clickOrderNow);
    final info = await getIt<HomeUseCases>().watchRestaurantInfo().first;
    final number = info.text('whatsapp_number', '201124497981');
    final uri = Uri.https('wa.me', '/$number', {
      'text': info.text(
        'hero_order_whatsapp_message',
        'مرحباً، أريد طلب من مطعم أسماك الزفر',
      ),
    });
    final launcher = launchUrlFn ?? launchUrl;
    await launcher(uri, mode: .externalApplication);
  }

  void _handleExplore() {
    _logEvent(AnalyticsEvents.clickExploreMenu);
    onExplore();
  }

  Future<void> _logEvent(String name) async {
    try {
      if (await getIt<ConsentService>().isGranted()) {
        await getIt<AnalyticsService>().logEvent(name: name);
      }
    } catch (_) {
      // Analytics is best-effort and must never break the action.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.textTheme;

    return Column(
      crossAxisAlignment: .start,
      spacing: 10.h,
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: _order,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.brandGold,
                  foregroundColor: colors.brandNavyDeep,
                  minimumSize: Size(0, 52.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: .circular(9999.r),
                  ),
                  textStyle: theme.labelLarge?.copyWith(fontWeight: .w800),
                ),
                child: const SiteText('hero_cta_order', 'اطلب الآن'),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: OutlinedButton(
                onPressed: _handleExplore,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.onPrimary,
                  side: BorderSide(
                    color: colors.onPrimary.withValues(alpha: 0.6),
                  ),
                  minimumSize: Size(0, 52.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: .circular(9999.r),
                  ),
                  textStyle: theme.labelLarge?.copyWith(fontWeight: .w700),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: .min,
                    children: [
                      Icon(
                        Icons.restaurant_menu_rounded,
                        size: 18.r,
                        color: colors.brandGold,
                      ),
                      SizedBox(width: 6.w),
                      const SiteText('hero_cta_explore', 'استكشف القائمة'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
