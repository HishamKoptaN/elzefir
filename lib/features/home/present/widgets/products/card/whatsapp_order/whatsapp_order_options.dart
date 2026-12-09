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
    return WhatsAppOrderQuantity.parse(rawSetting);
  }
  return [
    for (final count in const [1, 2, 3, 4])
      WhatsAppOrderQuantity(label: '$count × $unit'),
  ];
}
