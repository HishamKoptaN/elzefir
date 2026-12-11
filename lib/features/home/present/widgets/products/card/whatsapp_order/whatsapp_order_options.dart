import 'package:elzefir/features/products/domain/entities/product_entity.dart';

import 'whatsapp_order_quantity.dart';

/// مفتاح إعداد الداشبورد لقائمة أوزان الطلب عبر واتساب.
const whatsAppQuantitiesSettingKey = 'whatsapp_order_quantities';

/// هل وحدة البيع بالوزن (كجم)؟ الوحدة الفارغة تعني كجم للمنتجات القديمة.
bool isWeightUnit(String unit) {
  final value = unit.trim();
  if (value.isEmpty) return true;
  final lower = value.toLowerCase();
  return value.contains('كجم') ||
      value.contains('كيلو') ||
      lower.contains('kg');
}

/// خيارات الكمية المناسبة لوحدة بيع المنتج:
/// أوزان يتحكم فيها الداشبورد للكيلو، وعدّ بسيط لبقية الوحدات (طبق / قطعة).
List<WhatsAppOrderQuantity> quantityOptionsFor(
  ProductEntity product,
  String rawSetting,
) {
  final unit = product.priceUnitLabel;
  if (isWeightUnit(unit)) {
    final options = WhatsAppOrderQuantity.parse(rawSetting);
    final allowed = product.availableWeights;
    if (allowed.isEmpty) return options;
    final filtered = options
        .where(
          (option) => allowed.any(
            (weight) => (weight - option.kilograms).abs() < 0.001,
          ),
        )
        .toList();
    // إعداد خاطئ أو وزن غير معروف لا يجب أن يترك المنتج بلا خيارات.
    return filtered.isEmpty ? options : filtered;
  }
  return [
    for (final count in const [1, 2, 3, 4])
      WhatsAppOrderQuantity(label: '$count × $unit'),
  ];
}
