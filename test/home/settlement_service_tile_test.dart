import 'package:elzefir/core/widgets/custom_image.dart';
import 'package:elzefir/features/home/present/widgets/products/settlement_service_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Map<String, dynamic> service,
  VoidCallback? onOrder,
}) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) => MaterialApp(
        home: Scaffold(
          body: SettlementServiceTile(
            service: service,
            onOrder: onOrder ?? () {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('يعرض الصورة والاسم والسعر عند وجودها', (tester) async {
    await _pump(
      tester,
      service: {
        'name': 'تنظيف',
        'description': 'وصف',
        'price': 25,
        'image': 'images/placeholder.png',
      },
    );

    expect(find.byType(CustomImage), findsOneWidget);
    expect(find.text('تنظيف'), findsOneWidget);
    expect(find.text('25 ج.م'), findsOneWidget);
  });

  testWidgets('يتجاهل الصورة الفارغة ويستدعي الطلب', (tester) async {
    var ordered = false;
    await _pump(
      tester,
      service: {'name': 'نقل', 'price': 10, 'image': '  '},
      onOrder: () => ordered = true,
    );

    expect(find.byType(CustomImage), findsNothing);

    await tester.tap(find.text('طلب الخدمة عبر الواتساب'));
    expect(ordered, isTrue);
  });
}
