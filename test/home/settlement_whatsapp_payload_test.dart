import 'dart:async';

import 'package:elzefir/features/home/present/widgets/products/settlement_section.dart';
import 'package:elzefir/features/home/present/widgets/products/settlement_whatsapp.dart';
import 'package:elzefir/features/home/present/widgets/site_text/site_text_cache.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

const service = <String, dynamic>{
  'name': 'مشوي خارجي منظف',
  'description': 'تنظيف دون تقطيع',
  'price': 50,
  'priceUnit': 'السعر للكيلو',
  'type': 'grilled',
};

void main() {
  testWidgets('SettlementSection reuses its services stream on rebuild', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    var factoryCalls = 0;
    final section = SettlementSection(
      servicesStreamFactory: () {
        factoryCalls++;
        return const Stream.empty();
      },
    );

    Future<void> pump() async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(360, 690),
          builder: (context, _) => MaterialApp(home: Scaffold(body: section)),
        ),
      );
      await tester.pump();
    }

    await pump();
    await pump();

    expect(factoryCalls, 1);
  });

  testWidgets('SettlementSection sends actual per-service whatsapp payload', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await SiteTextCache.clear();
    await SiteTextCache.save(const {
      'settlement_whatsapp_message': 'طلب {name}\nالوصف {description}\nالسعر {price}\nالوحدة {priceUnit}\nالنوع {type}',
    });
    await SiteTextCache.load();

    Uri? launchedUri;
    await _pumpSettlement(
      tester,
      launchUrlFn: (uri, {LaunchMode? mode}) async {
        launchedUri = uri;
        return true;
      },
    );

    await tester.tap(find.text('طلب الخدمة عبر الواتساب'));
    await tester.pumpAndSettle();

    final text = launchedUri?.queryParameters['text'] ?? '';
    expect(launchedUri?.host, 'wa.me');
    expect(launchedUri?.path, '/201124497981');
    expect(text, contains('طلب مشوي خارجي منظف'));
    expect(text, contains('الوصف تنظيف دون تقطيع'));
    expect(text, contains('السعر 50'));
    expect(text, contains('الوحدة السعر للكيلو'));
    expect(text, contains('النوع grilled'));
  });

  testWidgets('launch result after dispose shows no feedback', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final completer = Completer<bool>();
    await _pumpSettlement(
      tester,
      launchUrlFn: (uri, {LaunchMode? mode}) => completer.future,
    );

    await tester.tap(find.text('طلب الخدمة عبر الواتساب'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    completer.complete(false);
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('تعذر فتح واتساب. حاول مرة أخرى.'), findsNothing);
  });
}

Future<void> _pumpSettlement(
  WidgetTester tester, {
  required Future<bool> Function(Uri, {LaunchMode mode}) launchUrlFn,
}) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) => MaterialApp(
        home: Scaffold(
          body: SettlementSection(
            servicesStream: Stream.value([service]),
            launchUrlFn: launchUrlFn,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
