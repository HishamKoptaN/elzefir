import 'dart:async';

import 'package:elzefir/features/home/present/widgets/products/settlement_section.dart';
import 'package:elzefir/features/home/present/widgets/products/settlement_services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'settlementServiceOrder accepts integers and numeric strings safely',
    () {
      expect(settlementServiceOrder({'order': 2}), 2);
      expect(settlementServiceOrder({'order': '3'}), 3);
      expect(settlementServiceOrder({'order': ' 4 '}), 4);
      expect(settlementServiceOrder({'order': '1.5'}), 0);
      expect(settlementServiceOrder({'order': 'invalid'}), 0);
      expect(settlementServiceOrder({'order': -1}), -1);
      expect(settlementServiceOrder(const {}), 0);
    },
  );

  test(
    'visibleSettlementServices sorts order and filters only available=false',
    () {
      final services = visibleSettlementServices([
        {'name': 'later', 'order': '10'},
        {'name': 'hidden', 'order': 1, 'available': false},
        {'name': 'first', 'order': 1},
        {'name': 'middle', 'order': '2'},
        {'name': 'implicitly-available'},
      ]);

      expect(services.map((service) => service['name']), [
        'implicitly-available',
        'first',
        'middle',
        'later',
      ]);
      expect(services.first['available'], isNull);
    },
  );

  test('serviceWithDocumentId keeps stored id and fills the missing one', () {
    expect(serviceWithDocumentId('doc1', {'id': 'stored'})['id'], 'stored');
    expect(serviceWithDocumentId('doc1', {'name': 'x'})['id'], 'doc1');
    expect(serviceWithDocumentId('doc1', {'name': 'x'})['name'], 'x');
  });

  testWidgets('SettlementSection renders live service updates', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = StreamController<List<Map<String, dynamic>>>();
    addTearDown(controller.close);

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: SettlementSection(servicesStream: controller.stream),
          ),
        ),
      ),
    );

    controller.add([
      {'name': 'خدمة ثانية', 'description': 'وصف', 'order': '2'},
      {'name': 'خدمة أولى', 'description': 'وصف', 'order': '1'},
      {'name': 'مخفية', 'description': 'وصف', 'order': 0, 'available': false},
    ]);
    await tester.pumpAndSettle();

    expect(find.text('خدمة أولى'), findsOneWidget);
    expect(find.text('خدمة ثانية'), findsOneWidget);
    expect(find.text('مخفية'), findsNothing);

    controller.add([
      {'name': 'خدمة معدلة', 'description': 'وصف جديد', 'order': 1},
      {'name': 'خدمة ثانية', 'description': 'وصف', 'order': 0},
      {'name': 'مخفية', 'description': 'وصف', 'order': 2, 'available': true},
    ]);
    await tester.pumpAndSettle();

    expect(find.text('خدمة أولى'), findsNothing);
    expect(find.text('خدمة معدلة'), findsOneWidget);
    expect(find.text('وصف جديد'), findsOneWidget);
    expect(find.text('مخفية'), findsOneWidget);
  });
}
