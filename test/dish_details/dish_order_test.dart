import 'package:elzefir/features/dish_details/present/dish_order.dart';
import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dish_details_fixture.dart';

const _product = ProductEntity(
  name: 'سمك بوري بلدي',
  price: '180',
  priceUnit: 'كجم',
  image: 'images/placeholder.png',
);

void main() {
  setUpAll(loadCairoFont);

  test('رسالة الطلب تجمع كل اختيارات الصفحة', () {
    final message = buildDishOrderMessage(
      productName: 'سمك بوري بلدي',
      quantity: WhatsAppOrderQuantity.defaults[2],
      weightKg: 1.5,
      cookingMethod: 'سنجاري إسكندراني بالفرن',
      doneness: 'مظبوطة طرية',
      spice: 'شطة خفيفة',
      addons: ['أرز صيادية', 'طحينة'],
      total: 260,
    );

    expect(message, contains('الطبق: سمك بوري بلدي'));
    expect(message, contains('الكمية: كيلو'));
    expect(message, contains('الوزن: 1.5 كجم'));
    expect(message, contains('طريقة الطهي: سنجاري إسكندراني بالفرن'));
    expect(message, contains('درجة التسوية: مظبوطة طرية'));
    expect(message, contains('مستوى الشطة: شطة خفيفة'));
    expect(message, contains('الإضافات: أرز صيادية، طحينة'));
    expect(message, contains('الإجمالي: 260 ج.م'));
  });

  test('رسالة الطبق تستخدم القالب القادم من لوحة التحكم', () {
    final message = buildDishOrderMessage(
      productName: 'سمك بوري بلدي',
      quantity: WhatsAppOrderQuantity.defaults[2],
      weightKg: 1.5,
      cookingMethod: 'مشوي',
      doneness: 'مظبوطة',
      spice: 'حار',
      addons: const [],
      total: 260,
      template: 'طلب مخصص {product_name}: {quantity} — {total} ج.م',
    );

    expect(message, 'طلب مخصص سمك بوري بلدي: كيلو — 260 ج.م');
  });

  test('رسالة الطلب تكتب «بدون» عند غياب الإضافات', () {
    final message = buildDishOrderMessage(
      productName: 'نقل',
      quantity: WhatsAppOrderQuantity.defaults.first,
      weightKg: 1,
      cookingMethod: 'مشوي',
      doneness: 'كاملة',
      spice: 'حار',
      addons: const [],
      total: 100,
    );

    expect(message, contains('الإضافات: بدون'));
  });

  testWidgets('زر اطلب الآن يفتح اختيار الطريقة ثم الكمية للواتساب', (
    tester,
  ) async {
    await pumpDishDetails(tester, product: _product);

    await tester.tap(find.text('اطلب الآن'));
    await tester.pumpAndSettle();
    expect(find.text('اختار طريقة الطلب:'), findsOneWidget);
    expect(find.text('اتصال بالمطعم'), findsOneWidget);
    expect(find.text('طلب عبر واتساب'), findsOneWidget);

    await tester.tap(find.text('طلب عبر واتساب'));
    await tester.pumpAndSettle();
    expect(find.text('اختار الكمية المطلوبة:'), findsOneWidget);

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('اختار الكمية المطلوبة:'), findsNothing);
  });

  testWidgets('إلغاء اختيار طريقة الطلب يغلق الديالوج بأمان', (tester) async {
    await pumpDishDetails(tester, product: _product);

    await tester.tap(find.text('اطلب الآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(find.text('اختار طريقة الطلب:'), findsNothing);
    expect(find.text('اختار الكمية المطلوبة:'), findsNothing);
  });
}
