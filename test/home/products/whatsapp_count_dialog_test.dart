import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_dialog.dart';
import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _openDialog(
  WidgetTester tester,
  void Function(WhatsAppOrderQuantity?) onResult,
) async {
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
                    final result = await WhatsAppOrderDialog.show(
                      context,
                      options: WhatsAppOrderQuantity.defaults,
                      fishDefaultWeightKg: 0.5,
                    );
                    onResult(result);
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
}

void main() {
  testWidgets('count mode returns the count with approximate weight', (
    tester,
  ) async {
    WhatsAppOrderQuantity? result;
    await _openDialog(tester, (value) => result = value);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('بالعدد'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '4');
    await tester.enterText(find.byType(TextField).at(1), '0.5');
    await tester.pump();

    await tester.tap(find.text('تأكيد وإرسال'));
    await tester.pumpAndSettle();

    expect(result?.label, '4 سمكات (≈ 2 كجم)');
    expect(result?.kilograms, 2);
  });

  testWidgets('cancel in count mode returns null', (tester) async {
    var called = false;
    WhatsAppOrderQuantity? result;
    await _openDialog(tester, (value) {
      called = true;
      result = value;
    });

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('بالعدد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(called, isTrue);
    expect(result, isNull);
  });
}
