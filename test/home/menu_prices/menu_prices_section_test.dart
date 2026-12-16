import 'package:elzefir/features/home/present/widgets/menu_prices_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'menu_prices_fixture.dart';

void main() {
  testWidgets('يعرض المتاح فقط مع السعر والمدة', (tester) async {
    await pumpMenuPrices(tester);

    expect(find.text('سمك بوري'), findsOneWidget);
    expect(find.text('جمبري'), findsOneWidget);
    expect(find.text('غير متاح'), findsNothing);
    expect(find.textContaining('مدة التسوية'), findsOneWidget);
    expect(find.textContaining('ج.م'), findsWidgets);
  });

  testWidgets('البحث والتصفية بالفئة يضيّقان النتائج', (tester) async {
    await pumpMenuPrices(tester);

    await tester.tap(find.text('قشريات'));
    await tester.pumpAndSettle();
    expect(find.text('جمبري'), findsOneWidget);
    expect(find.text('سمك بوري'), findsNothing);

    await tester.enterText(find.byType(TextField), 'غير موجود');
    await tester.pumpAndSettle();
    expect(find.text('لا توجد نتائج مطابقة'), findsOneWidget);
  });

  testWidgets('زر الإضافة يضيف المنتج للسلة', (tester) async {
    final (_, cart) = await pumpMenuPrices(tester);

    await tester.tap(find.byIcon(Icons.add_shopping_cart).first);
    await tester.pump();

    expect(cart.state.single.name, 'سمك بوري');
    expect(cart.state.single.quantity, 1);
  });

  test('formatSettlementTime يصوغ المدد المختلفة', () {
    expect(formatSettlementTime(0), '');
    expect(formatSettlementTime(1), contains('دقيقة واحدة'));
    expect(formatSettlementTime(2), contains('دقيقتان'));
    expect(formatSettlementTime(30), contains('دقيقة'));
  });
}
