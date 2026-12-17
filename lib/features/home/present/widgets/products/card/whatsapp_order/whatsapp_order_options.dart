import 'package:elzefir/features/products/domain/entities/product_entity.dart';

import 'quantity/fish_count_options.dart';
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

/// يقصر الأوزان على المسموح للمنتج؛ القائمة الفارغة تعني كل الأوزان.
List<WhatsAppOrderQuantity> filterWeightOptions(
  List<WhatsAppOrderQuantity> options,
  List<double> allowed,
) {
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

/// خيارات الطلب بالوزن: أوزان الداشبورد ثم أعداد السمك بوزنها التقريبي.
List<WhatsAppOrderQuantity> weightOptionsFor({
  required String rawSetting,
  required List<double> availableWeights,
  required double averageWeightKg,
}) {
  return [
    ...filterWeightOptions(
      WhatsAppOrderQuantity.parse(rawSetting),
      availableWeights,
    ),
    ...fishCountQuantities(averageWeightKg: averageWeightKg),
  ];
}

/// خيارات الكمية المناسبة لوحدة بيع المنتج:
/// أوزان يتحكم فيها الداشبورد للكيلو، وعدّ بسيط لبقية الوحدات (طبق / قطعة).
/// تمرير [fishAverageWeightKg] يضيف خيارات الطلب بالعدد للسمك.
List<WhatsAppOrderQuantity> quantityOptionsFor(
  ProductEntity product,
  String rawSetting, {
  double fishAverageWeightKg = 0,
}) {
  final unit = product.priceUnitLabel;
  if (isWeightUnit(unit)) {
    return weightOptionsFor(
      rawSetting: rawSetting,
      availableWeights: product.availableWeights,
      averageWeightKg: fishAverageWeightKg,
    );
  }
  return [
    for (final count in const [1, 2, 3, 4])
      WhatsAppOrderQuantity(label: '$count × $unit'),
  ];
}
