import 'package:elzefir/core/utils/whatsapp_template.dart';

/// مفتاح إعداد الداشبورد لنص رسالة طلب المنتج عبر واتساب.
const productOrderWhatsAppMessageKey = 'product_order_whatsapp_message';

/// القالب الافتراضي عند عدم ضبط الرسالة من الداشبورد.
const productOrderWhatsAppMessageTemplate =
    'طلب منتج من مطعم أسماك الزفر:\n'
    'المنتج: {product}\n'
    'الكمية: {quantity}\n'
    '\n'
    'ايه تقييمك؟\n'
    'وهل عندك اقتراحات؟';

/// خيار كمية منتج جاهز لطلبه عبر واتساب.
class WhatsAppOrderQuantity {
  const WhatsAppOrderQuantity({required this.label, this.kilograms = 0});

  /// النص الظاهر للعميل والمُرسل في رسالة واتساب.
  final String label;

  /// الكمية بالكيلوجرام، وصفر للوحدات التي لا تُوزن (طبق / قطعة).
  final double kilograms;

  /// هل الخيار وزن حقيقي يمكن ضرب سعر الكيلو فيه؟
  bool get isWeight => kilograms > 0;

  @override
  bool operator ==(Object other) {
    return other is WhatsAppOrderQuantity &&
        other.label == label &&
        other.kilograms == kilograms;
  }

  @override
  int get hashCode => Object.hash(label, kilograms);

  /// القيم الافتراضية عند عدم ضبط الكميات من الداشبورد.
  static const defaults = <WhatsAppOrderQuantity>[
    WhatsAppOrderQuantity(label: 'ثمن كيلو', kilograms: 0.125),
    WhatsAppOrderQuantity(label: 'نص كيلو', kilograms: 0.5),
    WhatsAppOrderQuantity(label: 'كيلو', kilograms: 1),
    WhatsAppOrderQuantity(label: 'كيلو ونص', kilograms: 1.5),
    WhatsAppOrderQuantity(label: 'اتنين كيلو', kilograms: 2),
    WhatsAppOrderQuantity(label: 'اتنين كيلو ونص', kilograms: 2.5),
  ];

  /// يقرأ إعداد الداشبورد: سطر لكل كمية بالصيغة `العنوان | الوزن بالكيلو`.
  /// الأسطر غير الصالحة تُتجاهل، وعند عدم وجود سطر صالح تُستخدم الافتراضية.
  static List<WhatsAppOrderQuantity> parse(String raw) {
    final items = <WhatsAppOrderQuantity>[];
    for (final line in raw.split('\n')) {
      final parts = line.split('|');
      if (parts.length < 2) continue;
      final label = parts[0].trim();
      final kilograms = _parseKilograms(parts[1]);
      if (label.isEmpty || kilograms == null || kilograms <= 0) continue;
      if (items.any((item) => item.label == label)) continue;
      items.add(WhatsAppOrderQuantity(label: label, kilograms: kilograms));
    }
    return items.isEmpty ? defaults : items;
  }

  /// يقبل الأرقام العربية (٠-٩) والفاصلة العشرية العربية (٫) أو (,).
  static double? _parseKilograms(String raw) {
    final normalized = raw
        .trim()
        .replaceAllMapped(
          RegExp('[٠-٩]'),
          (match) => '${match[0]!.codeUnitAt(0) - 0x0660}',
        )
        .replaceAll('٫', '.')
        .replaceAll('،', '.')
        .replaceAll(',', '.');
    return double.tryParse(normalized);
  }
}

/// يبني رسالة الطلب من قالب الداشبورد مع تعويض اسم المنتج والكمية.
String buildWhatsAppOrderMessage({
  required String productName,
  required String quantityLabel,
  String template = productOrderWhatsAppMessageTemplate,
}) {
  return renderWhatsAppTemplate(template, {
    'product': productName.trim(),
    'quantity': quantityLabel,
  });
}
