/// خيار كمية منتج جاهز لطلبه عبر واتساب.
class WhatsAppOrderQuantity {
  const WhatsAppOrderQuantity({required this.label, this.kilograms = 0});

  /// النص الظاهر للعميل والمُرسل في رسالة واتساب.
  final String label;

  /// الكمية بالكيلوجرام، وصفر للوحدات التي لا تُوزن (طبق / قطعة).
  final double kilograms;

  /// هل الخيار وزن حقيقي يمكن ضرب سعر الكيلو فيه؟
  bool get isWeight => kilograms > 0;

  /// القيم الافتراضية عند عدم ضبط الكميات من الداشبورد.
  static const defaults = <WhatsAppOrderQuantity>[
    WhatsAppOrderQuantity(label: 'ثمن كيلو', kilograms: 0.125),
    WhatsAppOrderQuantity(label: 'نص كيلو', kilograms: 0.5),
    WhatsAppOrderQuantity(label: 'كيلو', kilograms: 1),
    WhatsAppOrderQuantity(label: 'اتنين كيلو', kilograms: 2),
  ];

  /// يقرأ إعداد الداشبورد: سطر لكل كمية بالصيغة `العنوان | الوزن بالكيلو`.
  /// الأسطر غير الصالحة تُتجاهل، وعند عدم وجود سطر صالح تُستخدم الافتراضية.
  static List<WhatsAppOrderQuantity> parse(String raw) {
    final items = <WhatsAppOrderQuantity>[];
    for (final line in raw.split('\n')) {
      final parts = line.split('|');
      if (parts.length < 2) continue;
      final label = parts[0].trim();
      final kilograms = double.tryParse(parts[1].trim());
      if (label.isEmpty || kilograms == null || kilograms <= 0) continue;
      items.add(WhatsAppOrderQuantity(label: label, kilograms: kilograms));
    }
    return items.isEmpty ? defaults : items;
  }
}

/// يبني رسالة الطلب المُرسلة إلى رقم المطعم عبر واتساب.
String buildWhatsAppOrderMessage({
  required String productName,
  required String quantityLabel,
}) {
  return [
    'طلب منتج من مطعم أسماك الزفر:',
    'المنتج: ${productName.trim()}',
    'الكمية: $quantityLabel',
    '',
    'ايه تقييمك؟',
    'وهل عندك اقتراحات؟',
  ].join('\n');
}
