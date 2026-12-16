import 'package:elzefir/features/cart/present/cart_cubit.dart';
import 'package:elzefir/features/cart/present/cart_panel.dart';
import 'package:elzefir/features/home/present/widgets/site_text/site_text_cache.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'pickup_fixture.dart';

void main() {
  testWidgets('CartPanel sends the actual rendered whatsapp payload', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await SiteTextCache.clear();
    await SiteTextCache.save(const {
      'cart_whatsapp_header': 'طلب من الداشبورد',
      'cart_whatsapp_item_price': ' — {price}',
      'whatsapp_number': '01012345678',
    });
    await SiteTextCache.load();

    Uri? launchedUri;
    LaunchMode? launchedMode;
    const product = ProductEntity(id: '1', name: 'بوري مشوي', price: '330');
    final pickup = futurePickup();
    final cart = CartCubit()
      ..addProduct(product)
      ..setRequestedPickupAt(pickup);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: BlocProvider<CartCubit>.value(
              value: cart,
              child: CartPanel(
                launchUrlFn: (uri, {LaunchMode? mode}) async {
                  launchedUri = uri;
                  launchedMode = mode;
                  return true;
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('أرسل طلب واتساب'));
    await tester.pumpAndSettle();

    expect(launchedUri, isNotNull);
    expect(launchedUri!.scheme, 'https');
    expect(launchedUri!.host, 'wa.me');
    expect(launchedUri!.path, '/201012345678');
    expect(launchedMode, LaunchMode.externalApplication);

    final text = launchedUri!.queryParameters['text'] ?? '';
    expect(text, contains('طلب من الداشبورد'));
    expect(text, contains('عدد الأصناف: 1'));
    expect(text, contains('1× بوري مشوي — 330'));
    expect(
      text,
      contains('الموعد المطلوب للاستلام: ${formatRequestedPickupAt(pickup)}'),
    );
    expect(
      text,
      contains('السعر تقديري، يرجى تأكيد السعر وساعات العمل قبل التجهيز.'),
    );
  });
}
