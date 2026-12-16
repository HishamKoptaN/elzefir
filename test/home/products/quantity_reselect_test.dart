import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_dialog.dart';
import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('every option can be re-selected after choosing another', (
    tester,
  ) async {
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

    final options = WhatsAppOrderQuantity.defaults;
    for (final target in options) {
      result = null;
      final other = options.firstWhere((option) => option != target);

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(other.label));
      await tester.pump();
      await tester.tap(find.text(target.label));
      await tester.pump();
      await tester.tap(find.text('تأكيد وإرسال'));
      await tester.pumpAndSettle();

      expect(result, target, reason: 're-selecting ${target.label} failed');
    }
  });
}
