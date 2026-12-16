import 'package:elzefir/core/widgets/custom_image.dart';
import 'package:elzefir/features/dish_details/present/views/dish_details_view.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/dish_details_fixture.dart';

const _product = ProductEntity(
  name: 'سمك بوري بلدي',
  price: '180',
  priceUnit: 'كجم',
  image: 'images/placeholder.png',
);

Future<void> _scrollTo(
  WidgetTester tester,
  Finder target, {
  double delta = 300,
}) async {
  await tester.scrollUntilVisible(
    target,
    delta,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadCairoFont);

  testWidgets('يعرض بيانات المنتج والإجمالي الافتراضي', (tester) async {
    await pumpDishDetails(tester, product: _product);

    expect(find.text('سمك بوري بلدي'), findsOneWidget);
    expect(
      tester.widget<CustomImage>(find.byType(CustomImage).first).image,
      'images/placeholder.png',
    );
    expect(find.text('180'), findsOneWidget);
    expect(find.text('لكل 1 كجم نيء'), findsOneWidget);
    expect(find.text('195'), findsOneWidget);
  });

  testWidgets('الوزن وطريقة الطهي يحدّثان الإجمالي', (tester) async {
    await pumpDishDetails(tester, product: _product);

    await _scrollTo(tester, find.text('2 كجم'));
    await tester.tap(find.text('2 كجم'));
    await tester.pumpAndSettle();
    expect(find.text('375'), findsOneWidget);

    await _scrollTo(tester, find.text('مشوي بالردة على الصاج'), delta: -300);
    await tester.tap(find.text('مشوي بالردة على الصاج'));
    await tester.pumpAndSettle();
    expect(find.text('360'), findsOneWidget);
  });

  testWidgets('اختيار درجة التسوية يحدّث مجموعة الراديو', (tester) async {
    await pumpDishDetails(tester, product: _product);

    await _scrollTo(tester, find.text('تسوية كاملة ومحمرة'));
    await tester.tap(find.text('تسوية كاملة ومحمرة'));
    await tester.pumpAndSettle();

    final groups = tester
        .widgetList<RadioGroup<String>>(find.byType(RadioGroup<String>));
    expect(groups.any((group) => group.groupValue == 'well_done'), isTrue);
  });

  testWidgets('اختيار إضافة جانبية يزيد الإجمالي', (tester) async {
    await pumpDishDetails(tester, product: _product);

    await _scrollTo(tester, find.text('أرز صيادية بلدي بالبصل المكرمل'));
    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('220'), findsOneWidget);
  });

  testWidgets('زر الرجوع يعود للشاشة السابقة', (tester) async {
    await tester.pumpWidget(
      dishDetailsApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const DishDetailsView(product: _product),
                ),
              ),
              child: const Text('فتح'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('فتح'));
    await tester.pumpAndSettle();
    expect(find.byType(DishDetailsView), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pumpAndSettle();
    expect(find.byType(DishDetailsView), findsNothing);
    expect(find.text('فتح'), findsOneWidget);
  });
}
