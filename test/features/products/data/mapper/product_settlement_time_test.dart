import 'package:elzefir/core/theme/app_theme.dart';
import 'package:elzefir/features/home/present/widgets/menu_prices_section.dart';
import 'package:elzefir/features/home/present/widgets/price_item.dart';
import 'package:elzefir/features/products/data/mapper/products_mapper.dart';
import 'package:elzefir/features/products/data/model/product_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_arabic_number/to_arabic_number.dart';

void main() {
  group('settlementTime', () {
    test('يصيغ المدة العربية والصيغ المفردة والجمع', () {
      expect(formatSettlementTime(0), '');
      expect(formatSettlementTime(1), 'مدة التسوية دقيقة واحدة');
      expect(formatSettlementTime(2), 'مدة التسوية دقيقتان');
      expect(formatSettlementTime(3), 'مدة التسوية ٣ دقائق');
      expect(formatSettlementTime(11), 'مدة التسوية ١١ دقيقة');
      expect(formatSettlementTime(25), 'مدة التسوية ٢٥ دقيقة');
    });

    test('يُقرأ من Firestore ويُترجم إلى الكيان', () {
      final product = ProductModel(
        id: 7,
        price: '120',
        settlementTime: 25,
      ).toEntity();

      expect(product.settlementTime, 25);
    });

    test('المنتجات القديمة بدون حقل تحصل على صفر', () {
      expect(ProductModel(id: 7).toEntity().settlementTime, 0);
    });

    testWidgets('يظهر في منيو الأسعار كمدة بالدقائق', (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(360, 690),
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: PriceItem(
                name: 'بوري مشوي',
                price: '120',
                durationLabel: 'مدة التسوية ${Arabic.number('25')} دقيقة',
              ),
            ),
          ),
        ),
      );

      expect(
        find.text('مدة التسوية ${Arabic.number('25')} دقيقة'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('لا يتجاوز عرض 320 بكسل مع اسم ومدة طويلين', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(360, 690),
          builder: (context, _) => MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 320,
                  child: PriceItem(
                    name: 'بوري مشوي بلدي فاخر كبير الحجم',
                    price: '1250',
                    durationLabel: 'مدة التسوية ٢٥ دقيقة',
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
