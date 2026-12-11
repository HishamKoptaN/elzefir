import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../site_text/site_text.dart';
import 'settlement_whatsapp.dart';

/// يفتح واتساب لطلب خدمة تسوية، مع تنبيه عند تعذّر الفتح.
Future<void> launchSettlementOrder({
  required BuildContext context,
  required Map<String, dynamic> service,
  Future<bool> Function(Uri, {LaunchMode mode})? launchUrlFn,
}) async {
  final template = await siteTextValue(
    settlementWhatsAppMessageKey,
    settlementWhatsAppMessageTemplate,
  );
  if (!context.mounted) return;
  final launcher = launchUrlFn ?? launchUrl;
  try {
    final launched = await launcher(
      settlementWhatsAppUri(service, template),
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) showSettlementLaunchFailure(context);
  } catch (_) {
    if (context.mounted) showSettlementLaunchFailure(context);
  }
}

/// رسالة موحدة عند فشل فتح واتساب.
void showSettlementLaunchFailure(BuildContext context) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('تعذر فتح واتساب. حاول مرة أخرى.')),
  );
}
