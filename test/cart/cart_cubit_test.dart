import 'package:elzefir/features/cart/present/cart_cubit.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pickup_fixture.dart';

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

  test('renders dashboard templates for every generated whatsapp line', () {
    final cubit = CartCubit();
    const product = ProductEntity(id: '1', name: 'بوري مشوي', price: '330');
    final pickup = futurePickup();
    cubit
      ..addProduct(product)
      ..addProduct(product)
      ..setRequestedPickupAt(pickup);

    final message = cubit.whatsAppMessageWithTemplates(const {
      'cart_whatsapp_header': 'طلب جديد',
      'cart_whatsapp_item_count': 'العدد {count}',
      'cart_whatsapp_item': '{quantity} {name}{price_suffix}',
      'cart_whatsapp_item_price': ' بسعر {price}',
      'cart_whatsapp_requested_pickup': 'الاستلام {datetime}',
      'cart_whatsapp_price_note': 'أكّد السعر',
    });

    expect(message, contains('طلب جديد'));
    expect(message, contains('العدد 2'));
    expect(message, contains('2 بوري مشوي بسعر 330'));
    expect(message, contains('الاستلام ${formatRequestedPickupAt(pickup)}'));
    expect(message, contains('أكّد السعر'));
    expect(message, isNot(contains('مطعم أسماك الزفر')));

    final uri = cubit.whatsAppUriWithTemplates(const {
      'cart_whatsapp_header': 'طلب جديد',
    });
    expect(uri.queryParameters['text'], contains('طلب جديد'));
  });

  test(
    'price suffix keeps spacing when a saved template loses leading space',
    () {
      final cubit = CartCubit();
      const product = ProductEntity(id: '1', name: 'بوري مشوي', price: '330');
      cubit.addProduct(product);

      final message = cubit.whatsAppMessageWithTemplates(const {
        'cart_whatsapp_item_price': '— {price}',
      });

      expect(message, contains('بوري مشوي — 330'));
    },
  );

  test('موعد استلام محدد اختياري داخل رسالة الطلب', () {
    final cubit = CartCubit();
    const product = ProductEntity(id: '1', name: 'بوري مشوي', price: '330');
    cubit.addProduct(product);
    expect(cubit.whatsAppMessage, isNot(contains('الموعد المطلوب للاستلام')));

    final pickup = futurePickup();
    cubit.setRequestedPickupAt(pickup);
    expect(cubit.requestedPickupAt, pickup);
    expect(cubit.whatsAppMessage, contains('الموعد المطلوب للاستلام'));
    expect(cubit.whatsAppMessage, contains(formatRequestedPickupAt(pickup)));

    cubit.setRequestedPickupAt(null);
    expect(cubit.whatsAppMessage, isNot(contains('الموعد المطلوب للاستلام')));
  });
}
