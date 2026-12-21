import 'package:elzefir/features/products/data/mapper/product_doc_normalizer.dart';
import 'package:elzefir/features/products/data/model/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeProductDoc', () {
    test('يحوّل السعر الرقمي والمعرف النصي إلى الأنواع المتوقعة', () {
      final data = normalizeProductDoc({'id': '10', 'price': 250, 'name': 7});

      expect(data['id'], 10);
      expect(data['price'], '250');
      expect(data['name'], '7');
    });

    test('ينظّف الأوزان ويتخطى القيم غير الرقمية', () {
      final data = normalizeProductDoc({
        'availableWeights': ['0.5', 1, null, 'abc', 2.25],
      });

      expect(data['availableWeights'], [0.5, 1.0, 2.25]);
    });

    test('يحوّل المنطقي النصي ويترك غير الصالح فارغًا', () {
      final data = normalizeProductDoc({
        'available': 'true',
        'isFeatured': 0,
        'isMostRequested': 'غير معروف',
      });

      expect(data['available'], isTrue);
      expect(data['isFeatured'], isFalse);
      expect(data['isMostRequested'], isNull);
    });

    test('يطبّع السعر والوقت والوحدة الرقمية', () {
      final data = normalizeProductDoc({
        'priceUnit': 3,
        'settlementTime': '30',
        'price': 99.5,
      });

      expect(data['priceUnit'], '3');
      expect(data['settlementTime'], 30);
      expect(data['price'], '99.5');
    });

    test('يحوّل خرائط المفاتيح غير النصية إلى مفاتيح نصية', () {
      final data = normalizeProductDoc({
        'category': {1: 'a', 'name': 'أسماك'},
      });

      final category = data['category'] as Map<String, dynamic>;
      expect(category['name'], 'أسماك');
      expect(category['1'], 'a');
    });

    test('يتخطى عناصر قوائم الخرائط غير الصالحة', () {
      final data = normalizeProductDoc({
        'cookingMethods': [
          {'id': 1, 'name': 'مشوي'},
          'نص تالف',
        ],
        'category': 'ليست خريطة',
      });

      expect(data['cookingMethods'], [
        {'id': 1, 'name': 'مشوي'},
      ]);
      expect(data['category'], isNull);
    });
  });

  test('النموذج يتحول بعد التطبيع بدل أن يرمي استثناء', () {
    final model = ProductModel.fromJson(
      normalizeProductDoc({
        'id': '10',
        'price': 250,
        'name': 'سمك بوري',
        'available': 'true',
        'availableWeights': ['0.5', 1],
      }),
    );

    expect(model.id, 10);
    expect(model.price, '250');
    expect(model.available, isTrue);
    expect(model.availableWeights, [0.5, 1.0]);
  });
}
