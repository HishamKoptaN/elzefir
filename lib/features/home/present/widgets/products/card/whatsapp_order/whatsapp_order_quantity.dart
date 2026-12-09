/// خيار كمية منتج جاهز لطلبه عبر واتساب.
class WhatsAppOrderQuantity {
  const WhatsAppOrderQuantity({required this.label, required this.kilograms});

  /// النص الظاهر للعميل والمُرسل في رسالة واتساب.
  final String label;

  /// الكمية بالكيلوجرام، للاستخدام الدقيق داخل التطبيق.
  final double kilograms;

  /// خيارات الكمية المعتمدة للطلب عبر واتساب.
  static const presets = <WhatsAppOrderQuantity>[
    WhatsAppOrderQuantity(label: 'ثمن كيلو', kilograms: 0.125),
    WhatsAppOrderQuantity(label: 'نص كيلو', kilograms: 0.5),
    WhatsAppOrderQuantity(label: 'كيلو', kilograms: 1),
    WhatsAppOrderQuantity(label: 'اتنين كيلو', kilograms: 2),
  ];
}

/// يبني رسالة الطلب المُرسلة إلى رقم المطعم عبر واتساب.
String buildWhatsAppOrderMessage({
  required String productName,
  required WhatsAppOrderQuantity quantity,
}) {
  return [
    'طلب منتج من مطعم أسماك الزفر:',
    'المنتج: ${productName.trim()}',
    'الكمية: ${quantity.label}',
    '',
    'ايه تقييمك؟',
    'وهل عندك اقتراحات؟',
  ].join('\n');
}
