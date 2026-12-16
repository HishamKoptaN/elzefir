import 'dart:io';

import 'package:elzefir/features/dish_details/present/views/dish_details_view.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يحمّل خط Cairo الحقيقي حتى تكون قياسات النص واقعية في الاختبارات.
Future<void> loadCairoFont() async {
  final loader = FontLoader('Cairo');
  for (final weight in ['400', '500', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/cairo/Cairo-$weight.ttf')
        .readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

MaterialApp dishDetailsApp({required Widget home}) {
  return MaterialApp(
    theme: ThemeData(fontFamily: 'Cairo'),
    home: home,
  );
}

Future<void> pumpDishDetails(
  WidgetTester tester, {
  ProductEntity? product,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) =>
          dishDetailsApp(home: DishDetailsView(product: product)),
    ),
  );
  await tester.pump();
}
