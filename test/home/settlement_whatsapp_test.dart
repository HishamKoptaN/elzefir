import 'package:elzefir/features/home/present/widgets/products/settlement_section.dart';
import 'package:elzefir/features/home/present/widgets/products/settlement_whatsapp.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const first = <String, dynamic>{
  'name': 'مشوي خارجي منظف',
  'description': 'تنظيف دون تقطيع',
  'price': 50,
  'priceUnit': 'السعر للكيلو',
  'type': 'grilled',
};
const second = <String, dynamic>{
  'name': 'مقلي خارجي مع التنظيف',
  'description': 'تقلية وتنظيف',
  'price': 70,
  'priceUnit': 'للكيلو',
  'type': 'fried',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('settlementWhatsAppUri includes all details for each service', () {
    const template = '{name}|{description}|{price}|{priceUnit}|{type}|{name}';

    final firstText = settlementWhatsAppUri(
      first,
      template,
    ).queryParameters['text'];
    final secondText = settlementWhatsAppUri(
      second,
      template,
    ).queryParameters['text'];

    expect(firstText, contains('مشوي خارجي منظف'));
    expect(firstText, contains('تنظيف دون تقطيع'));
    expect(firstText, contains('50'));
    expect(firstText, contains('السعر للكيلو'));
    expect(firstText, contains('grilled'));
    expect(firstText, isNot(contains('مقلي خارجي مع التنظيف')));
    expect(secondText, contains('مقلي خارجي مع التنظيف'));
    expect(secondText, contains('70'));
    expect(secondText, contains('fried'));
    expect(firstText, isNot(equals(secondText)));
  });

  test('settlementWhatsAppUri uses title when name is empty', () {
    final text = settlementWhatsAppUri({
      ...first,
      'name': '',
      'title': 'اسم بديل',
    }, '{name}').queryParameters['text'];

    expect(text, 'اسم بديل');
  });

  testWidgets('launch failure shows feedback', (tester) async {
    await _pumpSettlement(
      tester,
      launchUrlFn: (uri, {LaunchMode? mode}) async => false,
    );

    await tester.tap(find.text('طلب الخدمة عبر الواتساب'));
    await tester.pumpAndSettle();

    expect(find.text('تعذر فتح واتساب. حاول مرة أخرى.'), findsOneWidget);
  });

  testWidgets('launch errors show feedback', (tester) async {
    await _pumpSettlement(
      tester,
      launchUrlFn: (uri, {LaunchMode? mode}) async =>
          throw StateError('failed'),
    );

    await tester.tap(find.text('طلب الخدمة عبر الواتساب'));
    await tester.pumpAndSettle();

    expect(find.text('تعذر فتح واتساب. حاول مرة أخرى.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpSettlement(
  WidgetTester tester, {
  required Future<bool> Function(Uri, {LaunchMode mode}) launchUrlFn,
}) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) => MaterialApp(
        home: Scaffold(
          body: SettlementSection(
            servicesStream: Stream.value([first]),
            launchUrlFn: launchUrlFn,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
