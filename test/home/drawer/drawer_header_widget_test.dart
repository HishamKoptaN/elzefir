import 'dart:async';

import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:elzefir/features/home/present/widgets/drawer/drawer_header_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'drawer_header_fixture.dart';

void main() {
  testWidgets('يعرض الشعار والسلوجان وحالة الإغلاق عند انتهاء البث', (
    tester,
  ) async {
    await pumpDrawerHeader(tester, hours: Stream.value(null));

    expect(find.text('السمك على أصوله • طازج يومياً'), findsOneWidget);
    expect(find.text('مغلق الآن'), findsOneWidget);
  });

  testWidgets('يعرض جارٍ التحقق ثم مفتوح عند وصول البيانات', (tester) async {
    final controller = StreamController<WorkingHoursEntity?>();
    addTearDown(controller.close);
    await pumpDrawerHeader(tester, hours: controller.stream);

    expect(find.text('جارٍ التحقق من الحالة'), findsOneWidget);

    controller.add(openAllDay);
    await tester.pump();
    await tester.pump();
    expect(find.text('مفتوح الآن لاستقبال الطلبات'), findsOneWidget);
  });

  testWidgets('زر الإغلاق يعود للشاشة السابقة', (tester) async {
    await pumpDrawerHeader(
      tester,
      hours: Stream.value(null),
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    body: DrawerHeaderWidget(
                      pulseAnimation: const AlwaysStoppedAnimation<double>(1),
                    ),
                  ),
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
    expect(find.byType(DrawerHeaderWidget), findsOneWidget);

    final close = find
        .descendant(
          of: find.byType(DrawerHeaderWidget),
          matching: find.byType(InkWell),
        )
        .first;
    await tester.tap(close);
    await tester.pumpAndSettle();

    expect(find.byType(DrawerHeaderWidget), findsNothing);
    expect(find.text('فتح'), findsOneWidget);
  });
}
