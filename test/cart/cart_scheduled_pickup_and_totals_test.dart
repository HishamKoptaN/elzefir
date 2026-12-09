import 'package:elzefir/features/cart/present/cart_cubit.dart';
import 'package:elzefir/features/cart/present/cart_panel.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('scheduled pickup guard', () {
    test('initialDate clamps existing value to firstDate and lastDate', () {
      final now = DateTime(2026, 12, 9, 12);
      final firstDate = DateTime(2026, 12, 9);
      final lastDate = now.add(const Duration(days: scheduledPickupMaxDays));

      expect(scheduledPickupInitialDate(null, now: now), now);
      expect(
        scheduledPickupInitialDate(now.add(const Duration(hours: 1)), now: now),
        now.add(const Duration(hours: 1)),
      );
      expect(scheduledPickupInitialDate(firstDate, now: now), firstDate);
      expect(
        scheduledPickupInitialDate(
          now.subtract(const Duration(days: 1)),
          now: now,
        ),
        firstDate,
      );
      expect(
        scheduledPickupInitialDate(
          lastDate.add(const Duration(days: 1)),
          now: now,
        ),
        lastDate,
      );
      expect(scheduledPickupInitialDate(lastDate, now: now), lastDate);
    });

    test(
      'setRequestedPickupAt accepts future but rejects past and overflow',
      () {
        final cubit = CartCubit()..addProduct(_product);
        final future = DateTime.now().add(const Duration(days: 1));
        cubit.setRequestedPickupAt(future);
        expect(cubit.requestedPickupAt, future);

        final current = cubit.requestedPickupAt;
        cubit.setRequestedPickupAt(DateTime(1970));
        expect(cubit.requestedPickupAt, current);
        cubit.setRequestedPickupAt(
          DateTime.now().add(const Duration(days: scheduledPickupMaxDays + 1)),
        );
        expect(cubit.requestedPickupAt, current);
        cubit.setRequestedPickupAt(
          DateTime.now().subtract(Duration(seconds: 1)),
        );
        expect(cubit.requestedPickupAt, current);

        cubit.setRequestedPickupAt(null);
        expect(cubit.requestedPickupAt, isNull);
      },
    );
  });

  group('cart totals', () {
    test('unitPrice unitTotal orderTotal grandTotal use raw numeric price', () {
      const first = CartItem(
        id: '1',
        name: 'بوري',
        price: '330.50',
        quantity: 2,
      );
      const second = CartItem(
        id: '2',
        name: 'بلطي',
        price: '1,000',
        quantity: 1,
      );

      expect(first.unitPrice, 330.5);
      expect(first.unitTotal, 661);
      expect(second.unitPrice, 1000);
      expect(second.unitTotal, 1000);
      expect(formatCartNumber(first.unitTotal), '661');

      final cubit = CartCubit();
      // Use numeric values through public add + quantity API.
      cubit
        ..addProduct(_productWithPrice('330.50'))
        ..increment('1')
        ..setQuantity('1', 2);
      expect(cubit.orderTotal, 661);
      expect(cubit.grandTotal, 661);
      expect(cubit.orderTotal, cubit.grandTotal);
    });

    test('invalid NaN Infinity and empty prices contribute no totals', () {
      for (final price in ['', 'invalid', 'NaN', 'Infinity', '-Infinity']) {
        final item = CartItem(id: '1', name: 'x', price: price, quantity: 3);
        expect(item.unitPrice, isNull, reason: price);
        expect(item.unitTotal, 0, reason: price);
      }
    });

    test('whatsapp message contains per-item and order totals', () {
      final cubit = CartCubit()
        ..addProduct(_productWithPrice('330.50'))
        ..increment('1');
      final message = cubit.whatsAppMessageWithTemplates(const {
        'cart_whatsapp_item_total': 'unit={unitTotal}',
        'cart_whatsapp_totals': 'order={orderTotal} grand={grandTotal}',
      });

      expect(message, contains('unit=661'));
      expect(message, contains('order=661 grand=661'));
    });
  });
}

const _product = ProductEntity(id: '1', name: 'x', price: '10');

ProductEntity _productWithPrice(String price) {
  return ProductEntity(id: '1', name: 'x', price: price);
}
