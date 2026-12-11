import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parse accepts Arabic numerals and decimal separators', () {
    final parsed = WhatsAppOrderQuantity.parse(
      'نص كيلو | ٠٫٥\nنص كيلو | 0.5\nربع كيلو | ٠,٢٥',
    );

    expect(parsed.map((q) => q.label).toList(), ['نص كيلو', 'ربع كيلو']);
    expect(parsed.map((q) => q.kilograms).toList(), [0.5, 0.25]);
  });

  test('options with the same value are equal', () {
    expect(
      WhatsAppOrderQuantity.parse('كيلو | 1').single,
      WhatsAppOrderQuantity.parse('كيلو | 1').single,
    );
  });
}
