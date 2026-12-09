import 'package:elzefir/features/home/present/widgets/drawer/drawer_footer_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

Future<void> _pump(WidgetTester tester) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) =>
          const MaterialApp(home: Scaffold(body: DrawerFooterWidget())),
    ),
  );
}

void main() {
  testWidgets('يعرض حقوق النشر', (tester) async {
    await _pump(tester);

    expect(find.text('Elzefir Seafood © 2025'), findsOneWidget);
    expect(find.textContaining('جميع الحقوق محفوظة'), findsOneWidget);
  });

  testWidgets('يعرض أزرار التواصل الثلاثة', (tester) async {
    await _pump(tester);

    expect(find.byType(FaIcon), findsNWidgets(3));
    expect(find.byType(InkWell), findsNWidgets(3));
    expect(
      find.byWidgetPredicate((w) {
        return w is FaIcon && w.icon == FontAwesomeIcons.facebookF;
      }),
      findsOneWidget,
    );
  });
}
