import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/quantity/fish_count_options.dart';
import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_dialog.dart';
import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_options.dart';
import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WhatsAppOrderQuantity', () {
    test('defaults include eighth to two and a half kilos', () {
      final defaults = WhatsAppOrderQuantity.defaults;
      expect(defaults.map((q) => q.label).toList(), [
        'ثمن كيلو',
        'نص كيلو',
        'كيلو',
        'كيلو ونص',
        'اتنين كيلو',
        'اتنين كيلو ونص',
      ]);
      expect(defaults.map((q) => q.kilograms).toList(), [
        0.125,
        0.5,
        1,
        1.5,
        2,
        2.5,
      ]);
    });

    test('parse reads dashboard lines and ignores invalid ones', () {
      final parsed = WhatsAppOrderQuantity.parse(
        'ربع كيلو | 0.25\nسطر غلط\nكيلو | 1\nنص كيلو | abc\n | 3',
      );
      expect(parsed.map((q) => q.label).toList(), ['ربع كيلو', 'كيلو']);
      expect(parsed.map((q) => q.kilograms).toList(), [0.25, 1]);
    });

    test('parse يقبل الأرقام العربية والفاصلة العشرية العربية', () {
      final parsed = WhatsAppOrderQuantity.parse('نص كيلو | ٠٫٥');

      expect(parsed.single.label, 'نص كيلو');
      expect(parsed.single.kilograms, 0.5);
    });

    test('رسالة الطلب تستخدم قالب الداشبورد', () {
      final message = buildWhatsAppOrderMessage(
        productName: 'سلمون',
        quantityLabel: 'كيلو',
        template: 'طلب {product}: {quantity}',
      );

      expect(message, 'طلب سلمون: كيلو');
    });

    test('parse يتجاهل السطر المكرر بنفس العنوان', () {
      final parsed = WhatsAppOrderQuantity.parse('كيلو | 1\nكيلو | 2');

      expect(parsed, [
        const WhatsAppOrderQuantity(label: 'كيلو', kilograms: 1),
      ]);
    });

    test('parse falls back to defaults when setting is empty', () {
      expect(WhatsAppOrderQuantity.parse(''), WhatsAppOrderQuantity.defaults);
    });

    test('message contains product, quantity, rating and suggestions', () {
      final message = buildWhatsAppOrderMessage(
        productName: '  سلمون  ',
        quantityLabel: 'نص كيلو',
      );
      expect(message, contains('المنتج: سلمون'));
      expect(message, contains('الكمية: نص كيلو'));
      expect(message, contains('ايه تقييمك؟'));
      expect(message, contains('وهل عندك اقتراحات؟'));
    });
  });

  group('quantityOptionsFor', () {
    test('weight products use the dashboard weights', () {
      final options = quantityOptionsFor(
        const ProductEntity(name: 'سلمون', priceUnit: 'كجم'),
        'ربع كيلو | 0.25',
      );
      expect(options.single.label, 'ربع كيلو');
    });

    test('plate products count by unit instead of weights', () {
      final options = quantityOptionsFor(
        const ProductEntity(name: 'طبق مشكل', priceUnit: 'طبق'),
        'نص كيلو | 0.5',
      );
      expect(options.first.label, '1 × طبق');
      expect(options.every((option) => !option.isWeight), isTrue);
    });
  });

  group('الطلب بالعدد', () {
    test('يبني عنوان العدد مع الوزن التقريبي', () {
      expect(
        fishCountLabel(count: 1, totalWeightKg: 0.5),
        '1 سمكة (حوالي 0.5 كجم)',
      );
      expect(
        fishCountLabel(count: 2, totalWeightKg: 1),
        '2 سمكتين (حوالي 1 كجم)',
      );
      expect(
        fishCountLabel(count: 4, totalWeightKg: 2),
        '4 سمكات (حوالي 2 كجم)',
      );
    });

    test('الوزن الافتراضي يُستخدم عند إعداد فارغ أو خاطئ', () {
      expect(fishAverageWeightFrom(''), defaultFishAverageWeightKg);
      expect(fishAverageWeightFrom('abc'), defaultFishAverageWeightKg);
    });

    test('يقرأ متوسط الوزن بالأرقام العربية', () {
      expect(fishAverageWeightFrom('٠٫٧٥'), 0.75);
    });
  });

  testWidgets('dialog returns chosen quantity on confirm', (tester) async {
    WhatsAppOrderQuantity? result;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) {
          return MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  return ElevatedButton(
                    onPressed: () async {
                      result = await WhatsAppOrderDialog.show(
                        context,
                        options: WhatsAppOrderQuantity.defaults,
                      );
                    },
                    child: const Text('open'),
                  );
                },
              ),
            ),
          );
        },
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('اختر طريقة وكَميّة الطلب'), findsOneWidget);

    await tester.tap(find.text('اتنين كيلو'));
    await tester.pump();
    await tester.tap(find.text('تأكيد وإرسال'));
    await tester.pumpAndSettle();

    expect(result?.label, 'اتنين كيلو');
    expect(result?.kilograms, 2);
  });
}
