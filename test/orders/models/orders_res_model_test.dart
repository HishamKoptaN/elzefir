import 'package:elzefir/features/orders/data/models/order/orders_res_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('OrdersResModel.fromJson يقرأ الطلبات وعناصرها ووحداتها', () {
    final model = OrdersResModel.fromJson({
      'data': [
        {
          'id': 11,
          'reference_id': 22,
          'created_at': '2026-12-17',
          'updated_at': '2026-12-17',
          'customer': {
            'full_name': 'أحمد',
            'mobile': 1000000000,
            'email': 'a@b.com',
          },
          'salla_order_items': [
            {
              'id': 5,
              'productName': 'بوري',
              'printed_name': 'بوري مشوي',
              'distribution_country': 'EG',
              'additions': 'أرز',
              'units': [
                {
                  'id': 7,
                  'unit_number': 1,
                  'execution_number': 'EX-1',
                  'documentation_link': 'https://doc.example',
                },
              ],
            },
          ],
        },
      ],
    });

    final order = model.orders!.single;
    expect(order.id, 11);
    expect(order.referenceId, 22);
    expect(order.createdAt, '2026-12-17');
    expect(order.customer?.fullName, 'أحمد');
    expect(order.customer?.mobile, 1000000000);
    final item = order.sallaOrderItems!.single;
    expect(item.productName, 'بوري');
    expect(item.printedName, 'بوري مشوي');
    expect(item.units!.single.unitNumber, 1);
    expect(item.units!.single.executionNumber, 'EX-1');
    expect(item.units!.single.documentationLink, 'https://doc.example');
    expect(model.meta, isNull);
  });

  test('يقرأ حالة الطلب والترقيم', () {
    final model = OrdersResModel.fromJson({
      'data': [
        {
          'id': 1,
          'salla_order_status': {'id': 2, 'name': 'جديد'},
        },
      ],
      'meta': {
        'total': 10,
        'total_pages': 2,
        'current_page': 1,
        'per_page': 5,
        'has_next_page': true,
        'has_previous_page': false,
      },
    });

    expect(model.orders!.single.sallaOrderStatus, isNotNull);
    expect(model.meta?.total, 10);
    expect(model.meta?.hasNextPage, isTrue);
  });

  test('toJson يكتب الحقول المسطحة', () {
    final model = OrdersResModel(
      orders: [OrderModel(id: 2, createdAt: 'x')],
    );

    final json = model.toJson();

    expect((json['data'] as List).length, 1);
    expect(json['meta'], isNull);
  });

  test('CustomerModel وValueModel يكتبان JSON', () {
    final customer = CustomerModel(
      fullName: 'أحمد',
      mobile: 1000000000,
      email: 'a@b.com',
    );
    final value = ValueModel(id: 1, name: 'سنجاري');

    expect(customer.toJson()['full_name'], 'أحمد');
    expect(value.toJson(), {'id': 1, 'name': 'سنجاري'});
  });

  test('UnitModel يكتب JSON', () {
    final unit = UnitModel(
      id: 7,
      unitNumber: 1,
      executionNumber: 'EX-1',
      documentationLink: 'https://doc.example',
    );

    final json = unit.toJson();

    expect(json['id'], 7);
    expect(json['unit_number'], 1);
    expect(json['execution_number'], 'EX-1');
    expect(json['documentation_link'], 'https://doc.example');
  });

  test('OrderModel toJson يكتب الحقول المسطحة', () {
    final order = OrderModel(
      id: 1,
      referenceId: 2,
      createdAt: 'a',
      updatedAt: 'b',
    );

    final json = order.toJson();

    expect(json['id'], 1);
    expect(json['reference_id'], 2);
    expect(json['created_at'], 'a');
    expect(json['updated_at'], 'b');
  });

  test('SallaOrderItemModel toJson يكتب الحقول', () {
    final item = SallaOrderItemModel(
      id: 5,
      productName: 'بوري',
      printedName: 'بوري مشوي',
      distributionCountry: 'EG',
      additions: 'أرز',
    );

    final json = item.toJson();

    expect(json['productName'], 'بوري');
    expect(json['printed_name'], 'بوري مشوي');
    expect(json['distribution_country'], 'EG');
    expect(json['additions'], 'أرز');
  });

  test('UnitModel يقرأ JSON ويقبل الغياب', () {
    final unit = UnitModel.fromJson({
      'id': 7,
      'unit_number': 2,
      'execution_number': 'E2',
      'documentation_link': 'https://d',
    });

    expect(unit.id, 7);
    expect(unit.unitNumber, 2);
    expect(unit.executionNumber, 'E2');
    expect(UnitModel.fromJson(const <String, dynamic>{}).id, isNull);
  });

  test('يقرأ meta مع غياب الطلبات', () {
    final model = OrdersResModel.fromJson({
      'meta': {'total': 0, 'current_page': 1},
    });

    expect(model.orders, isNull);
    expect(model.meta?.total, 0);
    expect(model.meta?.currentPage, 1);
  });

  test('OrdersResModel.fromJson يقبل استجابة فارغة', () {
    final model = OrdersResModel.fromJson(const <String, dynamic>{});

    expect(model.orders, isNull);
    expect(model.meta, isNull);
  });
}
