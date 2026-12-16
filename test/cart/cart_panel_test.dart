import 'package:elzefir/features/cart/present/cart_cubit.dart';
import 'package:elzefir/features/cart/present/cart_panel.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pickup_fixture.dart';

void main() {
  testWidgets('يعرض المنتجات والكميات ويتيح الموعد + إرسال واتساب', (
    tester,
  ) async {
    const first = ProductEntity(id: '1', name: 'بوري مشوي', price: '330');
    const second = ProductEntity(id: '2', name: 'بلطي', price: '280');
    final pickup = futurePickup();
    final cart = CartCubit()
      ..addProduct(first)
      ..addProduct(second)
      ..addProduct(first)
      ..setRequestedPickupAt(pickup);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: BlocProvider<CartCubit>.value(
              value: cart,
              child: const CartPanel(),
            ),
          ),
        ),
      ),
    );

    expect(find.text('بوري مشوي'), findsOneWidget);
    expect(find.text('بلطي'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('تغيير موعد الاستلام'), findsOneWidget);
    expect(find.text('بدون موعد محدد'), findsOneWidget);
    expect(
      find.text('الموعد المطلوب للاستلام: ${formatRequestedPickupAt(pickup)}'),
      findsOneWidget,
    );
    expect(find.text('أرسل طلب واتساب'), findsOneWidget);

    await tester.tap(find.byTooltip('زيادة الكمية').first);
    await tester.pump();
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('بدون موعد محدد'));
    await tester.pump();
    expect(find.text('بدون موعد محدد'), findsNothing);
    expect(find.text('تحديد موعد استلام'), findsOneWidget);
    expect(cart.requestedPickupAt, isNull);
    expect(tester.takeException(), isNull);
  });
}
