import 'package:elzefir/config/image_providers_config.dart';
import 'package:elzefir/features/categories/data/mapper/categories_mapper.dart';
import 'package:elzefir/features/categories/data/model/categories_res_model.dart';
import 'package:elzefir/features/products/data/mapper/products_mapper.dart';
import 'package:elzefir/features/products/data/model/product_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_arabic_number/to_arabic_number.dart';

void main() {
  group('ProductModelMapper', () {
    test('toEntity ينقل كل الحقول ويحوّل الأرقام العربية', () {
      const model = ProductModel(
        id: 5,
        name: 'سلمون',
        title: 'سلمون طازج',
        description: 'وصف',
        price: '180',
        priceUnit: 'كجم',
        settlementTime: 30,
        isFeatured: true,
        isMostRequested: true,
        available: false,
        availableWeights: [0.5, 1],
        category: CategoryModel(id: 3, name: 'أسماك'),
        cookingMethods: [CookingMethodModel(id: 1, name: 'مشوي')],
      );

      final entity = model.toEntity();

      expect(entity.id, '5');
      expect(entity.name, 'سلمون');
      expect(entity.title, 'سلمون طازج');
      expect(entity.description, 'وصف');
      expect(entity.price, Arabic.number('180'));
      expect(entity.priceUnit, 'كجم');
      expect(entity.settlementTime, 30);
      expect(entity.isFeatured, isTrue);
      expect(entity.isMostRequested, isTrue);
      expect(entity.available, isFalse);
      expect(entity.availableWeights, [0.5, 1]);
      expect(entity.category.name, 'أسماك');
      expect(entity.cookingMethods.single.name, 'مشوي');
    });

    test('toEntity يعتبر المنتج متاحًا افتراضيًا', () {
      const model = ProductModel(name: 'بلطي');

      final entity = model.toEntity();

      expect(entity.available, isTrue);
    });

    test('CookingMethodModel toEntity ينقل الحقول', () {
      const model = CookingMethodModel(
        id: 2,
        name: 'مقلي',
        price: '20',
        isDefault: true,
        isMostPopular: true,
      );

      final entity = model.toEntity();

      expect(entity.id, '2');
      expect(entity.name, 'مقلي');
      expect(entity.price, Arabic.number('20'));
      expect(entity.isDefault, isTrue);
      expect(entity.isMostPopular, isTrue);
    });

    test('AdditionModel toEntity ينقل الحقول', () {
      const model = AdditionModel(id: 4, name: 'طحينة', price: '15');

      final entity = model.toEntity();

      expect(entity.id, '4');
      expect(entity.name, 'طحينة');
      expect(entity.price, '15');
    });
  });

  group('ImageProvidersConfig', () {
    test('resolveImageUrl يترك الروابط الكاملة كما هي', () {
      expect(
        ImageProvidersConfig.resolveImageUrl('https://cdn.example/a.png'),
        'https://cdn.example/a.png',
      );
    });

    test('resolveImageUrl يحوّل المسار النسبي إلى رابط سحابي', () {
      final url = ImageProvidersConfig.resolveImageUrl('/fish/salmon.png');

      expect(url, contains('fish/salmon.png'));
      expect(url, startsWith('https://res.cloudinary.com'));
      expect(url, isNot(contains('//fish')));
    });

    test('resolveImageUrl يترك روابط http كما هي', () {
      expect(
        ImageProvidersConfig.resolveImageUrl('http://x/a.png'),
        'http://x/a.png',
      );
    });

    test('publicUrl ينتهي بشرطة مائلة', () {
      expect(ImageProvidersConfig.publicUrl, isNotEmpty);
      expect(ImageProvidersConfig.publicUrl.endsWith('/'), isTrue);
    });

    test('resolveImageUrl يرجع نصًا فارغًا عند غياب الصورة', () {
      expect(ImageProvidersConfig.resolveImageUrl(null), '');
      expect(ImageProvidersConfig.resolveImageUrl('  '), '');
    });
  });

  test('CategoryModel toEntity ينقل المعرف والاسم', () {
    const model = CategoryModel(id: 3, name: 'أسماك');

    final entity = model.toEntity();

    expect(entity.id, 3);
    expect(entity.name, 'أسماك');
  });
}
