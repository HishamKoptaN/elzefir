import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_dialog.dart';
import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WhatsAppOrderQuantity', () {
    test('presets include eighth, half, one, two kilos', () {
      final presets = WhatsAppOrderQuantity.presets;
      expect(presets.map((q) => q.label).toList(), [
        'ثمن كيلو',
        'نص كيلو',
        'كيلو',
        'اتنين كيلو',
      ]);
      expect(presets.map((q) => q.kilograms).toList(), [0.125, 0.5, 1, 2]);
    });

    test('message contains product, quantity, rating and suggestions', () {
      final message = buildWhatsAppOrderMessage(
        productName: '  سلمون  ',
        quantity: WhatsAppOrderQuantity.presets[1],
      );
      expect(message, contains('المنتج: سلمون'));
      expect(message, contains('الكمية: نص كيلو'));
      expect(message, contains('ايه تقييمك؟'));
      expect(message, contains('وهل عندك اقتراحات؟'));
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
                      result = await WhatsAppOrderDialog.show(context);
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
