import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_quantity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('renders the dashboard template with product and quantity', () {
    final message = buildWhatsAppOrderMessage(
      productName: ' سلمون ',
      quantityLabel: 'نص كيلو',
      template: 'طلب: {product}\nالكمية: {quantity}\nايه تقييمك؟',
    );

    expect(message, 'طلب: سلمون\nالكمية: نص كيلو\nايه تقييمك؟');
  });

  test('default template keeps the current wording', () {
    final message = buildWhatsAppOrderMessage(
      productName: 'سلمون',
      quantityLabel: 'كيلو',
    );

    expect(message, contains('طلب منتج من مطعم أسماك الزفر:'));
    expect(message, contains('المنتج: سلمون'));
    expect(message, contains('الكمية: كيلو'));
    expect(message, contains('ايه تقييمك؟'));
    expect(message, contains('وهل عندك اقتراحات؟'));
  });
}
