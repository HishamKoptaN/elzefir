import 'package:elzefir/features/cart/present/cart_cubit.dart';
import 'package:elzefir/features/dish_details/present/views/widgets/dish_cart_button.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('يضيف المنتج للسلة ويعرض تأكيداً', (tester) async {
    final cart = CartCubit();
    addTearDown(cart.close);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => BlocProvider<CartCubit>.value(
          value: cart,
          child: const MaterialApp(
            home: Scaffold(
              body: DishCartButton(
                product: ProductEntity(id: '1', name: 'بوري', price: '330'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('أضف للسلة'));
    await tester.pump();

    expect(cart.state.single.name, 'بوري');
    expect(cart.state.single.quantity, 1);
    expect(find.text('أُضيف الطبق إلى السلة'), findsOneWidget);
  });
}
