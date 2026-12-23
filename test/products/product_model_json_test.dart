import 'package:elzefir/features/categories/data/model/categories_res_model.dart';
import 'package:elzefir/features/products/data/model/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductModel.fromJson', () {
    test('يقرأ كل الحقول من مستند كامل', () {
      final model = ProductModel.fromJson({
        'id': 5,
        'name': 'سلمون',
        'title': 'سلمون طازج',
        'description': 'وصف',
        'price': '180',
        'priceUnit': 'كجم',
        'settlementTime': 30,
        'isFeatured': true,
        'isMostRequested': true,
        'available': false,
        'image': 'fish/salmon.png',
        'availableWeights': [0.5, 1, 2],
        'category': {'id': 3, 'name': 'أسماك'},
        'cookingMethods': [
          {'id': 1, 'name': 'مشوي', 'isDefault': true},
        ],
      });

      expect(model.id, 5);
      expect(model.name, 'سلمون');
      expect(model.price, '180');
      expect(model.priceUnit, 'كجم');
      expect(model.settlementTime, 30);
      expect(model.isFeatured, isTrue);
      expect(model.isMostRequested, isTrue);
      expect(model.available, isFalse);
      expect(model.availableWeights, [0.5, 1, 2]);
      expect(model.category?.name, 'أسماك');
      expect(model.cookingMethods?.single.name, 'مشوي');
      expect(model.cookingMethods?.single.isDefault, isTrue);
    });

    test('يرجع قيمًا فارغة لمستند ناقص', () {
      final model = ProductModel.fromJson(const <String, dynamic>{});

      expect(model.id, isNull);
      expect(model.name, isNull);
      expect(model.availableWeights, isNull);
      expect(model.category, isNull);
      expect(model.cookingMethods, isNull);
    });
  });

  test('toJson يعيد الحقول ويمكن قراءتها مجددًا', () {
    const model = ProductModel(
      id: 5,
      name: 'سلمون',
      price: '180',
      priceUnit: 'كجم',
      availableWeights: [0.5, 1],
    );

    final json = model.toJson();

    expect(json['id'], 5);
    expect(json['name'], 'سلمون');
    expect(json['availableWeights'], [0.5, 1]);

    final roundTrip = ProductModel.fromJson(json);
    expect(roundTrip.name, 'سلمون');
    expect(roundTrip.availableWeights, [0.5, 1]);
  });

  test('يتجاهل الحقول غير المعروفة في المستند', () {
    final model = ProductModel.fromJson({
      'name': 'سلمون',
      'unknown_field': 1,
      'nested_unknown': {'a': 'b'},
    });

    expect(model.name, 'سلمون');
  });

  test('يقرأ الفئة مع حقول زائدة', () {
    final model = ProductModel.fromJson({
      'category': {'id': 3, 'name': 'أسماك', 'extra': 1},
    });

    expect(model.category?.id, 3);
    expect(model.category?.name, 'أسماك');
  });

  test('CookingMethodModel وAdditionModel يقرآن JSON', () {
    final method = CookingMethodModel.fromJson({
      'id': 1,
      'name': 'مشوي',
      'isDefault': true,
    });
    final addition = AdditionModel.fromJson({
      'id': 2,
      'name': 'طحينة',
      'price': '15',
    });

    expect(method.name, 'مشوي');
    expect(method.isDefault, isTrue);
    expect(addition.name, 'طحينة');
    expect(addition.price, '15');
  });

  test('AdditionModel toJson يعيد الحقول', () {
    const model = AdditionModel(id: 2, name: 'طحينة', price: '15');

    final json = model.toJson();

    expect(json['id'], 2);
    expect(json['name'], 'طحينة');
    expect(json['price'], '15');
  });

  test('CookingMethodModel toJson يعيد الحقول', () {
    const model = CookingMethodModel(id: 1, name: 'مشوي', isDefault: true);

    final json = model.toJson();

    expect(json['id'], 1);
    expect(json['name'], 'مشوي');
    expect(json['isDefault'], isTrue);
  });

  test('CategoryModel toJson يعيد المفاتيح الأصلية', () {
    const model = CategoryModel(id: 3, name: 'أسماك');

    expect(model.toJson(), {'id': 3, 'name': 'أسماك'});
  });

  group('CategoryModel.fromJson', () {
    test('يقرأ المعرف والاسم', () {
      final model = CategoryModel.fromJson({'id': 3, 'name': 'أسماك'});

      expect(model.id, 3);
      expect(model.name, 'أسماك');
    });

    test('يستخدم القيم الافتراضية عند الغياب', () {
      final model = CategoryModel.fromJson(const <String, dynamic>{});

      expect(model.id, 0);
      expect(model.name, '');
    });
  });
}
