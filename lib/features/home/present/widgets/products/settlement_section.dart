import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/utils/extensions/theme_ext.dart';
import '../../../../../core/utils/whatsapp_template.dart';
import '../site_text/site_text.dart';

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
      (widget.servicesStreamFactory ?? _firestoreServicesStream)();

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
                Container(
                  width: .infinity,
                  margin: .only(top: 6.h),
                  padding: .all(8.r),
                  decoration: BoxDecoration(
                    color: context.colorScheme.brandCreamDark,
                    borderRadius: .circular(12.r),
                    border: .all(
                      color: context.colorScheme.brandGold.withValues(
                        alpha: 0.45,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: .stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: .start,
                              children: [
                                Text(
                                  s['name']?.toString() ?? '',
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    fontWeight: .w700,
                                  ),
                                ),
                                Text(
                                  s['description']?.toString() ?? '',
                                  style: context.textTheme.bodySmall?.copyWith(
                                    color: context.colorScheme.slateText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${s['price'] ?? ''} ج.م',
                            style: context.textTheme.bodyMedium?.copyWith(
                              fontWeight: .w900,
                              color: context.colorScheme.brandNavyDeep,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      FilledButton.icon(
                        onPressed: () async {
                          await _launchServiceOrder(context, s);
                        },
                        icon: const Icon(Icons.chat, size: 16),
                        style: FilledButton.styleFrom(
                          backgroundColor: context.colorScheme.brandGold,
                          foregroundColor: context.colorScheme.brandNavyDeep,
                        ),
                        label: const Text('طلب الخدمة عبر الواتساب'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _launchServiceOrder(
    BuildContext context,
    Map<String, dynamic> service,
  ) async {
    final template = await siteTextValue(
      settlementWhatsAppMessageKey,
      settlementWhatsAppMessageTemplate,
    );
    if (!context.mounted) return;
    await _launchWhatsApp(context, settlementWhatsAppUri(service, template));
  }

  Future<void> _launchWhatsApp(BuildContext context, Uri uri) async {
    final launcher = widget.launchUrlFn ?? launchUrl;
    try {
      final launched = await launcher(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) _showLaunchFailure(context);
    } catch (_) {
      if (context.mounted) _showLaunchFailure(context);
    }
  }

  void _showLaunchFailure(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر فتح واتساب. حاول مرة أخرى.')),
    );
  }
}

const settlementWhatsAppMessageKey = 'settlement_whatsapp_message';
const settlementWhatsAppMessageTemplate =
    'طلب خدمة تسوية السمك الخارجي من مطعم أسماك الزفر\n'
    'الخدمة: {name}\n'
    'الوصف: {description}\n'
    'السعر: {price} ج.م {priceUnit}\n'
    'النوع: {type}';

Uri settlementWhatsAppUri(Map<String, dynamic> service, String template) {
  final name = _serviceText(service, 'name').isEmpty
      ? _serviceText(service, 'title')
      : _serviceText(service, 'name');
  return Uri.https('wa.me', '/201124497981', {
    'text': renderWhatsAppTemplate(template, {
      'name': name,
      'description': _serviceText(service, 'description'),
      'price': _serviceText(service, 'price'),
      'priceUnit': _serviceText(service, 'priceUnit'),
      'type': _serviceText(service, 'type'),
    }),
  });
}

String _serviceText(Map<String, dynamic> service, String key) {
  final value = service[key];
  return value?.toString().trim() ?? '';
}

Stream<List<Map<String, dynamic>>> _firestoreServicesStream() {
  return FirebaseFirestore.instance
      .collection('services')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
}

List<Map<String, dynamic>> visibleSettlementServices(
  List<Map<String, dynamic>> services,
) {
  final visible =
      services.where((service) => service['available'] != false).toList()..sort(
        (a, b) =>
            settlementServiceOrder(a).compareTo(settlementServiceOrder(b)),
      );
  return visible;
}

int settlementServiceOrder(Map<String, dynamic> service) {
  final value = service['order'];
  if (value is int) return value;
  if (value is num && value.isFinite && value == value.truncate()) {
    return value.truncate();
  }
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}
