import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../site_text/site_text_cache.dart';

/// رقم الاتصال الافتراضي المعروض للعميل عند عدم ضبطه من لوحة التحكم.
const defaultOrderPhoneLabel = '01008673836';

/// رابط الاتصال الافتراضي بالصيغة `tel:`.
const defaultOrderPhoneUrl = 'tel:01008673836';

/// يبني رابط الاتصال من إعدادات لوحة التحكم.
///
/// يُفضَّل `phone_url` الجاهز بصيغة `tel:`، وإلا يُبنى الرابط من الرقم
/// الخام (`phone_url` أو `phone_label`) بعد إبقاء الأرقام وعلامة `+` فقط.
Uri buildOrderNowCallUri({String? phoneUrl, String? phoneLabel}) {
  final url = phoneUrl?.trim() ?? '';
  if (url.startsWith('tel:')) {
    return Uri.parse(url);
  }
  final label = phoneLabel?.trim() ?? '';
  final raw = label.isNotEmpty ? label : url;
  final number = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  return Uri.parse('tel:${number.isEmpty ? defaultOrderPhoneLabel : number}');
}

/// يفتح تطبيق الاتصال على رقم المطعم من إعدادات لوحة التحكم.
///
/// يعيد `true` عند نجاح الفتح، و`false` عند أي تعذّر.
Future<bool> launchOrderNowCall() async {
  try {
    final uri = buildOrderNowCallUri(
      phoneUrl: SiteTextCache.cachedValue('phone_url', ''),
      phoneLabel: SiteTextCache.cachedValue(
        'phone_label',
        defaultOrderPhoneLabel,
      ),
    );
    return await launchUrl(uri, mode: .externalApplication);
  } catch (_) {
    return false;
  }
}

/// يفتح الاتصال ويعرض رسالة خطأ موحّدة عند التعذّر.
Future<void> launchOrderNowCallWithFeedback(BuildContext context) async {
  final launched = await launchOrderNowCall();
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر إجراء الاتصال، جرّب تاني.')),
    );
  }
}
