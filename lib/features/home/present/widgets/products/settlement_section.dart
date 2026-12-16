import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/utils/extensions/theme_ext.dart';
import '../site_text/site_text.dart';
import 'settlement_order_launcher.dart';
import 'settlement_services.dart';
import 'settlement_service_tile.dart';

/// قسم «تسوية السمك الخارجي» — خدمات (`services`) لا منتجات.
class SettlementSection extends StatefulWidget {
  const SettlementSection({
    super.key,
    this.servicesStream,
    this.servicesStreamFactory,
    this.launchUrlFn,
  });

  final Stream<List<Map<String, dynamic>>>? servicesStream;
  final Stream<List<Map<String, dynamic>>> Function()? servicesStreamFactory;
  final Future<bool> Function(Uri, {LaunchMode mode})? launchUrlFn;

  @override
  State<SettlementSection> createState() => _SettlementSectionState();
}

class _SettlementSectionState extends State<SettlementSection> {
  late final Stream<List<Map<String, dynamic>>> _servicesStream =
      (widget.servicesStreamFactory ?? firestoreServicesStream)();

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty &&
        widget.servicesStream == null &&
        widget.servicesStreamFactory == null) {
      return const SizedBox.shrink();
    }
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.servicesStream ?? _servicesStream,
      builder: (context, snapshot) {
        final services = visibleSettlementServices(snapshot.data ?? const []);
        if (services.isEmpty) return const SizedBox.shrink();
        return Container(
          width: .infinity,
          padding: .all(10.r),
          decoration: BoxDecoration(
            color: context.colorScheme.brandCream,
            borderRadius: .circular(16.r),
            border: .all(
              color: context.colorScheme.brandGold.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              SiteText(
                'settlement_title',
                'تسوية السمك الخارجي',
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: .w900,
                  color: context.colorScheme.brandNavyDeep,
                ),
              ),
              SiteText(
                'settlement_price_note',
                'السعر للكيلو',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.slateText,
                ),
              ),
              SizedBox(height: 8.h),
              for (final s in services)
                SettlementServiceTile(
                  service: s,
                  onOrder: () {
                    launchSettlementOrder(
                      context: context,
                      service: s,
                      launchUrlFn: widget.launchUrlFn,
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

}
