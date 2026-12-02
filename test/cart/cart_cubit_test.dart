import 'package:elzefir/features/cart/present/cart_cubit.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('addProduct increments quantity and builds whatsapp uri', () {
    final cubit = CartCubit();
    const product = ProductEntity(id: '1', name: 'بوري مشوي', price: '330');
    cubit.addProduct(product);
    cubit.addProduct(product);
    expect(cubit.totalItems, 2);
    expect(cubit.state.single.quantity, 2);
    expect(cubit.whatsAppUri.toString(), contains('wa.me/201124497981'));
    expect(cubit.whatsAppUri.queryParameters['text'] ?? '', contains('2× بوري مشوي'));
  });
}
