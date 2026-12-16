import 'package:elzefir/features/dish_details/present/views/widgets/dish_interactive_fish_viewer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('يعرض تلميح الدوران ويستجيب للسحب الأفقي', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => const MaterialApp(
          home: Scaffold(
            body: DishInteractiveFishViewer(
              image: 'assets/images/landing_food_seabass.jpg',
              weight: 1,
              methodLabel: 'مشوي بالزيت والليمون',
            ),
          ),
        ),
      ),
    );

    expect(find.text('اسحب لتدوير السمكة'), findsOneWidget);
    expect(find.text('مشوي بالزيت والليمون'), findsOneWidget);

    final transform = find.byKey(const ValueKey('fish-transform'));
    final before = tester.widget<Transform>(transform).transform.storage[0];

    await tester.drag(
      find.byKey(const ValueKey('fish-drag-area')),
      const Offset(90, 0),
    );
    await tester.pump();

    final after = tester.widget<Transform>(transform).transform.storage[0];
    expect(after, isNot(before));
  });

  testWidgets('حجم السمكة يكبر مع الوزن', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => const MaterialApp(
          home: Scaffold(
            body: DishInteractiveFishViewer(
              image: 'assets/images/landing_food_seabass.jpg',
              weight: 2,
            ),
          ),
        ),
      ),
    );

    final scale = tester
        .widget<Transform>(find.byKey(const ValueKey('fish-transform')))
        .transform
        .storage[0];
    expect(scale, greaterThan(1));
  });
}
