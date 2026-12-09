import 'package:elzefir/features/home/present/widgets/drawer/drawer_quick_order_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) => const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: DrawerQuickOrderWidget()),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('يعرض قنوات الطلب السريع وأرقامها', (tester) async {
    await _pump(tester);

    expect(find.text('الطلب السريع والمباشر'), findsOneWidget);
    expect(find.text('اطلب مباشرة واتساب'), findsOneWidget);
    expect(find.text('01124497981'), findsOneWidget);
    expect(find.text('الخط الساخن والدليفري'), findsOneWidget);
    expect(find.text('01008673836'), findsOneWidget);
    expect(find.text('إرسال'), findsOneWidget);
    expect(find.text('اتصال'), findsOneWidget);
  });
}
