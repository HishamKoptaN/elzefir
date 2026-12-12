import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_options.dart';
import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const setting = 'ثمن كيلو | 0.125\nنص كيلو | 0.5\nكيلو | 1\nاتنين كيلو | 2';

  test('يعرض كل الأوزان عندما لا يحدد المنتج شيئاً', () {
    final options = quantityOptionsFor(
      const ProductEntity(priceUnit: 'كجم'),
      setting,
    );

    expect(options.map((option) => option.kilograms), [0.125, 0.5, 1, 2]);
  });

  test('يقصر الأوزان على المسموح للمنتج', () {
    final options = quantityOptionsFor(
      const ProductEntity(priceUnit: 'كجم', availableWeights: [0.5, 1]),
      setting,
    );

    expect(options.map((option) => option.kilograms), [0.5, 1]);
  });

  test('يعود لكل الأوزان إذا لم يطابق أي وزن مسموح', () {
    final options = quantityOptionsFor(
      const ProductEntity(priceUnit: 'كجم', availableWeights: [3]),
      setting,
    );

    expect(options.length, 4);
  });

  test('فلترة الخيارات تحترم الأوزان المسموحة', () {
    final options = WhatsAppOrderQuantity.parse(setting);
    final filtered = filterWeightOptions(options, [1, 2]);

    expect(filtered.map((option) => option.kilograms), [1, 2]);
    expect(filterWeightOptions(options, const []), options);
  });

  test('لا يؤثر على وحدات الطبق والقطعة', () {
    final options = quantityOptionsFor(
      const ProductEntity(priceUnit: 'طبق', availableWeights: [0.5]),
      setting,
    );

    expect(options.first.label, '1 × طبق');
    expect(options.length, 4);
  });
}
