import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/utils/extensions/theme_ext.dart';
import '../../../../../core/widgets/custom_image.dart';
import '../site_text/site_text.dart';

/// قسم «تسوية السمك الخارجي» — خدمات (`services`) لا منتجات.
class SettlementSection extends StatelessWidget {
  const SettlementSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('services')
          .orderBy('order')
          .get(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        final services = docs
            .map((d) => d.data())
            .where((s) => (s['available'] ?? true) == true)
            .toList()
          ..sort((a, b) => (a['order'] ?? 0).compareTo(b['order'] ?? 0));
        if (services.isEmpty) return const SizedBox.shrink();
        return Container(
          width: .infinity,
          padding: .all(10.r),
          decoration: BoxDecoration(
            color: context.colorScheme.brandCream,
            borderRadius: .circular(16.r),
            border: .all(color: context.colorScheme.brandGold.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              SiteText(
                'settlement_title',
                'تسوية السمك الخارجي',
                style: context.textTheme.titleSmall?.copyWith(fontWeight: .w900, color: context.colorScheme.brandNavyDeep),
              ),
              SiteText(
                'settlement_price_note',
                'السعر للكيلو',
                style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.slateText),
              ),
              SizedBox(height: 8.h),
              if ((services.first['image']?.toString() ?? '').isNotEmpty)
                ClipRRect(
                  borderRadius: .circular(12.r),
                  child: SizedBox(
                    height: 120.h,
                    width: .infinity,
                    child: CustomImage(image: services.first['image'].toString(), fit: .cover),
                  ),
                ),
              SizedBox(height: 8.h),
              for (final s in services)
                Container(
                  width: .infinity,
                  margin: .only(top: 6.h),
                  padding: .all(8.r),
                  decoration: BoxDecoration(
                    color: context.colorScheme.brandCreamDark,
                    borderRadius: .circular(12.r),
                    border: .all(color: context.colorScheme.brandGold.withValues(alpha: 0.45)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: .start,
                          children: [
                            Text(s['name']?.toString() ?? '', style: context.textTheme.bodyMedium?.copyWith(fontWeight: .w700)),
                            Text(s['description']?.toString() ?? '', style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.slateText)),
                          ],
                        ),
                      ),
                      Text('${s['price'] ?? ''} ج.م', style: context.textTheme.bodyMedium?.copyWith(fontWeight: .w900, color: context.colorScheme.brandNavyDeep)),
                    ],
                  ),
                ),
              SizedBox(height: 8.h),
              SizedBox(
                width: .infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final msg = Uri.encodeComponent('طلب خدمة تسوية السمك الخارجي من مطعم أسماك الزفر');
                    launchUrl(Uri.parse('https://wa.me/201124497981?text=$msg'), mode: LaunchMode.externalApplication);
                  },
                  icon: const Icon(Icons.chat, size: 16),
                  style: FilledButton.styleFrom(
                  backgroundColor: context.colorScheme.brandGold,
                  foregroundColor: context.colorScheme.brandNavyDeep,
                ),
                label: const Text('طلب الخدمة عبر الواتساب'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
