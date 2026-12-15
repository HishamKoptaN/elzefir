import '../../../../../core/utils/whatsapp_number.dart';
import '../../../../../core/utils/whatsapp_template.dart';

const settlementWhatsAppMessageKey = 'settlement_whatsapp_message';
const settlementWhatsAppMessageTemplate =
    'طلب خدمة تسوية السمك الخارجي من مطعم أسماك الزفر\n'
    'الخدمة: {name}\n'
    'الوصف: {description}\n'
    'السعر: {price} ج.م {priceUnit}\n'
    'النوع: {type}';

/// رابط واتساب لطلب خدمة تسوية مع تفاصيلها.
Uri settlementWhatsAppUri(
  Map<String, dynamic> service,
  String template, {
  String number = defaultWhatsAppNumber,
}) {
  final name = _serviceText(service, 'name').isEmpty
      ? _serviceText(service, 'title')
      : _serviceText(service, 'name');
  return Uri.https('wa.me', '/${normalizeWhatsAppNumber(number)}', {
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
