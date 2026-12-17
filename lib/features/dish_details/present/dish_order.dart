import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/whatsapp_number.dart';
import '../../../core/utils/whatsapp_template.dart';
import '../../home/present/widgets/products/card/order_now/order_now_call.dart';
import '../../home/present/widgets/products/card/order_now/order_now_choice_dialog.dart';
import '../../home/present/widgets/products/card/whatsapp_order/quantity/fish_count_options.dart';
import '../../home/present/widgets/products/card/whatsapp_order/whatsapp_order_dialog.dart';
import '../../home/present/widgets/products/card/whatsapp_order/whatsapp_order_options.dart';
import '../../home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import '../../home/present/widgets/site_text/site_text_cache.dart';

/// رقم واتساب المطعم الافتراضي بالصيغة الدولية بدون `+`.
const dishOrderFallbackNumber = defaultWhatsAppNumber;

/// مفتاح نص طلب الطبق القابل للتحرير من لوحة التحكم.
const dishOrderWhatsAppMessageKey = 'dish_order_whatsapp_message';

/// القالب الافتراضي لرسالة طلب الطبق.
const dishOrderWhatsAppMessageTemplate =
    'طلب طبق من مطعم أسماك الزفر:\n'
    'الطبق: {product_name}\n'
    'الكمية: {quantity}\n'
    'الوزن: {weight} كجم\n'
    'طريقة الطهي: {cooking_method}\n'
    'درجة التسوية: {doneness}\n'
    'مستوى الشطة: {spice}\n'
    'الإضافات: {addons}\n'
    'الإجمالي: {total} ج.م';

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
  String template = dishOrderWhatsAppMessageTemplate,
}) {
  return renderWhatsAppTemplate(template, {
    'product_name': productName.trim(),
    'quantity': quantity.label,
    'weight': weightKg.toStringAsFixed(1),
    'cooking_method': cookingMethod,
    'doneness': doneness,
    'spice': spice,
    'addons': addons.isEmpty ? 'بدون' : addons.join('، '),
    'total': total.toStringAsFixed(0),
  });
}

/// زر «اطلب الآن» لصفحة الطبق: اتصال بالمطعم أو طلب عبر واتساب.
///
/// اختيار الواتساب يكمل بنفس مسار [openDishWhatsAppOrder] الحالي:
/// اختيار الكمية ثم إرسال الرسالة الجاهزة بكل اختيارات الصفحة.
Future<void> openDishOrderNow({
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
  final choice = await OrderNowChoiceDialog.show(
    context,
    phoneLabel: SiteTextCache.cachedValue(
      'phone_label',
      defaultOrderPhoneLabel,
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == OrderNowChoice.call) {
    await launchOrderNowCallWithFeedback(context);
    return;
  }
  await openDishWhatsAppOrder(
    context: context,
    productName: productName,
    weightKg: weightKg,
    cookingMethod: cookingMethod,
    doneness: doneness,
    spice: spice,
    addons: addons,
    total: total,
    availableWeights: availableWeights,
  );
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
    fishDefaultWeightKg: fishAverageWeightFrom(
      SiteTextCache.cachedValue(fishAverageWeightSettingKey, ''),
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
    template: SiteTextCache.cachedValue(
      dishOrderWhatsAppMessageKey,
      dishOrderWhatsAppMessageTemplate,
    ),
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
    return normalizeWhatsAppNumber(raw);
  } catch (_) {
    return dishOrderFallbackNumber;
  }
}

void _showError(BuildContext context) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('تعذر فتح واتساب، جرّب تاني.')),
  );
}
