import 'package:elzefir/features/home/present/widgets/products/card/order_now/order_now_call.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildOrderNowCallUri', () {
    test('uses ready tel url from dashboard as is', () {
      final uri = buildOrderNowCallUri(phoneUrl: 'tel:01008673836');
      expect(uri.toString(), 'tel:01008673836');
    });

    test('builds tel uri from bare number in phone_url', () {
      final uri = buildOrderNowCallUri(phoneUrl: '01008673836');
      expect(uri.toString(), 'tel:01008673836');
    });

    test('falls back to phone_label and strips formatting', () {
      final uri = buildOrderNowCallUri(phoneLabel: ' 0100 867 3836 ');
      expect(uri.toString(), 'tel:01008673836');
    });

    test('falls back to default number when nothing is set', () {
      expect(buildOrderNowCallUri().toString(), 'tel:01008673836');
      expect(
        buildOrderNowCallUri(phoneUrl: '', phoneLabel: '').toString(),
        'tel:01008673836',
      );
    });
  });
}
