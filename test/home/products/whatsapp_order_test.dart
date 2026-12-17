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
    test('أعداد السمك تُبنى بوزن تقريبي', () {
      final options = fishCountQuantities(averageWeightKg: 0.5);

      expect(options.map((option) => option.label).toList(), [
        '1 سمكة (≈ 0.5 كجم)',
        '2 سمكتين (≈ 1 كجم)',
        '4 سمكات (≈ 2 كجم)',
      ]);
      expect(options.map((option) => option.kilograms).toList(), [0.5, 1, 2]);
    });

    test('الوزن الافتراضي يُستخدم عند إعداد فارغ أو خاطئ', () {
      expect(fishAverageWeightFrom(''), defaultFishAverageWeightKg);
      expect(fishAverageWeightFrom('abc'), defaultFishAverageWeightKg);
    });

    test('يقرأ متوسط الوزن بالأرقام العربية', () {
      expect(fishAverageWeightFrom('٠٫٧٥'), 0.75);
    });

    test('خيارات الوزن تجمع الأوزان وأعداد السمك', () {
      final options = weightOptionsFor(
        rawSetting: 'نص كيلو | 0.5',
        availableWeights: const [],
        averageWeightKg: 0.5,
      );

      expect(options.first.label, 'نص كيلو');
      expect(options.any((option) => option.label.contains('سمكات')), isTrue);
    });

    test('quantityOptionsFor يضيف الأعداد عند تمرير المتوسط', () {
      final options = quantityOptionsFor(
        const ProductEntity(name: 'سلمون', priceUnit: 'كجم'),
        'نص كيلو | 0.5',
        fishAverageWeightKg: 0.5,
      );

      expect(options.any((option) => option.label.contains('سمكة')), isTrue);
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
    expect(find.text('الطلب عبر واتساب'), findsOneWidget);

    await tester.tap(find.text('اتنين كيلو'));
    await tester.pump();
    await tester.tap(find.text('تأكيد وإرسال'));
    await tester.pumpAndSettle();

    expect(result?.label, 'اتنين كيلو');
    expect(result?.kilograms, 2);
  });
}
