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
    expect(
      cubit.whatsAppUri.queryParameters['text'] ?? '',
      contains('2× بوري مشوي'),
    );
  });

  test('تعديل كمية كل منتج بشكل مستقل', () {
    final cubit = CartCubit();
    const first = ProductEntity(id: '1', name: 'بوري مشوي', price: '330');
    const second = ProductEntity(id: '2', name: 'بلطي', price: '280');
    cubit
      ..addProduct(first)
      ..addProduct(second)
      ..addProduct(first)
      ..setQuantity('1', 4)
      ..decrement('1')
      ..increment('2')
      ..setQuantity('2', 2);

    expect(cubit.totalItems, 5);
    expect(cubit.state.firstWhere((e) => e.id == '1').quantity, 3);
    expect(cubit.state.firstWhere((e) => e.id == '2').quantity, 2);

    cubit.removeItem('2');
    expect(cubit.state, hasLength(1));
    cubit.setQuantity('1', 0);
    expect(cubit.state.isEmpty, isTrue);
    expect(cubit.requestedPickupAt, isNull);
  });

  test('موعد استلام محدد اختياري داخل رسالة الطلب', () {
    final cubit = CartCubit();
    const product = ProductEntity(id: '1', name: 'بوري مشوي', price: '330');
    cubit.addProduct(product);
    expect(cubit.whatsAppMessage, isNot(contains('الموعد المطلوب للاستلام')));

    cubit.setRequestedPickupAt(DateTime(2026, 12, 9, 14, 30));
    expect(cubit.requestedPickupAt, DateTime(2026, 12, 9, 14, 30));
    expect(cubit.whatsAppMessage, contains('الموعد المطلوب للاستلام'));
    expect(cubit.whatsAppMessage, contains('2026-12-09 14:30'));

    cubit.setRequestedPickupAt(null);
    expect(cubit.whatsAppMessage, isNot(contains('الموعد المطلوب للاستلام')));
  });
}
