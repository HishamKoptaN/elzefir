import 'package:elzefir/features/orders/present/views/widgets/orders/header/filters/date/time_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<DateTime>> _pump(WidgetTester tester, {DateTime? date}) async {
  final selected = <DateTime>[];
  var current = date;
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) => MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => CustomTimePicker(
              date: current,
              onTimeSelected: ({required DateTime date}) {
                selected.add(date);
                setState(() => current = date);
              },
            ),
          ),
        ),
      ),
    ),
  );
  return selected;
}

void main() {
  testWidgets('لا يعرض شيئاً بدون تاريخ', (tester) async {
    await _pump(tester);

    expect(find.byType(IconButton), findsNothing);
    expect(find.byType(GestureDetector), findsNothing);
  });

  testWidgets('يعرض الساعة بصيغة 12 ساعة والدقائق والفترة', (tester) async {
    await _pump(tester, date: DateTime(2026, 1, 1, 14, 5));

    expect(find.text('02'), findsOneWidget);
    expect(find.text('05'), findsOneWidget);
    expect(find.text('مساءً'), findsOneWidget);
  });

  testWidgets('أزرار الدقائق تتجاوز الحدود صعوداً وهبوطاً', (tester) async {
    final selected = await _pump(tester, date: DateTime(2026, 1, 1, 14, 59));

    await tester.tap(find.byIcon(Icons.keyboard_arrow_up).first);
    await tester.pump();
    expect(selected.last.minute, 0);
    expect(find.text('00'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down).first);
    await tester.pump();
    expect(selected.last.minute, 59);
  });

  testWidgets('أزرار الساعات تتجاوز الحدود والفترة تتبدل', (tester) async {
    final selected = await _pump(tester, date: DateTime(2026, 1, 1, 23, 15));

    await tester.tap(find.byIcon(Icons.keyboard_arrow_up).at(1));
    await tester.pump();
    expect(selected.last.hour, 0);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down).at(1));
    await tester.pump();
    expect(selected.last.hour, 23);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_up).at(2));
    await tester.pump();
    expect(selected.last.hour, 11);
  });
}
