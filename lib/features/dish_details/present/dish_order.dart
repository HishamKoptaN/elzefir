import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../home/present/widgets/products/card/whatsapp_order/whatsapp_order_dialog.dart';
import '../../home/present/widgets/products/card/whatsapp_order/whatsapp_order_options.dart';
import '../../home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import '../../home/present/widgets/site_text/site_text_cache.dart';

/// رقم واتساب المطعم الافتراضي بالصيغة الدولية بدون `+`.
const dishOrderFallbackNumber = '201124497981';

/// يبني رسالة طلب الطبق مع كل اختيارات صفحة التفاصيل.
String buildDishOrderMessage({
  required String productName,
  required WhatsAppOrderQuantity quantity,
  required double weightKg,
  required String cookingMethod,
  required String doneness,
  required String spice,
  required List<String> addons,
  required double total,
}) {
  return [
    'طلب طبق من مطعم أسماك الزفر:',
    'الطبق: ${productName.trim()}',
    'الكمية: ${quantity.label}',
    'الوزن: ${weightKg.toStringAsFixed(1)} كجم',
    'طريقة الطهي: $cookingMethod',
    'درجة التسوية: $doneness',
    'مستوى الشطة: $spice',
    'الإضافات: ${addons.isEmpty ? 'بدون' : addons.join('، ')}',
    'الإجمالي: ${total.toStringAsFixed(0)} ج.م',
  ].join('\n');
}

/// يفتح اختيار الكمية ثم واتساب برسالة الطلب المجمّعة.
Future<void> openDishWhatsAppOrder({
  required BuildContext context,
  required String productName,
  required double weightKg,
  required String cookingMethod,
  required String doneness,
  required String spice,
  required List<String> addons,
  required double total,
  List<double> availableWeights = const [],
}) async {
  final quantity = await WhatsAppOrderDialog.show(
    context,
    options: filterWeightOptions(
      WhatsAppOrderQuantity.parse(
        SiteTextCache.cachedValue(whatsAppQuantitiesSettingKey, ''),
      ),
      availableWeights,
    ),
  );
  if (quantity == null || !context.mounted) return;
  final message = buildDishOrderMessage(
    productName: productName,
    quantity: quantity,
    weightKg: weightKg,
    cookingMethod: cookingMethod,
    doneness: doneness,
    spice: spice,
    addons: addons,
    total: total,
  );
  try {
    final uri = Uri.https('wa.me', '/${_whatsAppNumber()}', {'text': message});
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) _showError(context);
  } catch (_) {
    if (context.mounted) _showError(context);
  }
}

String _whatsAppNumber() {
  try {
    final raw = SiteTextCache.cachedValue(
      'whatsapp_number',
      dishOrderFallbackNumber,
    );
    return _normalize(raw);
  } catch (_) {
    return dishOrderFallbackNumber;
  }
}

String _normalize(String raw) {
  var number = raw.trim().replaceAll(RegExp(r'[^0-9+]'), '');
  if (number.startsWith('+')) number = number.substring(1);
  if (number.startsWith('00')) number = number.substring(2);
  if (number.startsWith('0') && number.length == 11) {
    number = '20${number.substring(1)}';
  }
  return number.isEmpty ? dishOrderFallbackNumber : number;
}

void _showError(BuildContext context) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('تعذر فتح واتساب، جرّب تاني.')),
  );
}
