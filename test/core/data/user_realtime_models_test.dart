import 'package:elzefir/core/data/models/realtime_event_model.dart';
import 'package:elzefir/core/data/models/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('User يعتمد القيم الافتراضية عند غياب الحقول', () {
    final user = User.fromJson(const <String, dynamic>{});

    expect(user.id, -1);
    expect(user.avatar, '');
    expect(user.name, '');
    expect(user.phone, '');
    expect(user.status, isFalse);
    expect(user.email, isNull);
  });

  test('User يقرأ الحقول الكاملة والتواريخ', () {
    final user = User.fromJson({
      'id': 5,
      'avatar': 'a.png',
      'name': 'أحمد',
      'email': 'a@b.com',
      'phone': '0100',
      'online_offline': 'online',
      'status': true,
      'created_at': '2026-12-18T10:00:00.000',
      'updated_at': '2026-12-18T11:00:00.000',
    });

    expect(user.id, 5);
    expect(user.name, 'أحمد');
    expect(user.onlineOffline, 'online');
    expect(user.status, isTrue);
    expect(user.createdAt, DateTime(2026, 12, 18, 10));
  });

  test('User toJson يكتب الحقول ويمكن قراءتها مجددًا', () {
    final user = User(id: 5, name: 'أحمد', email: 'a@b.com');

    final json = user.toJson();

    expect(json['id'], 5);
    expect(json['name'], 'أحمد');
    expect(User.fromJson(json).email, 'a@b.com');
  });

  test('User copyWith يحدّث الحقل المعطى', () {
    final user = User(id: 1, name: 'أحمد');

    final updated = user.copyWith(name: 'محمد', status: true);

    expect(updated.id, 1);
    expect(updated.name, 'محمد');
    expect(updated.status, isTrue);
  });

  test('PackageModel وDistributionCountry يقرآن JSON', () {
    final package = PackageModel.fromJson({'id': 2, 'name': 'باقة'});
    final country = DistributionCountry.fromJson({'id': 3, 'name': 'مصر'});

    expect(package.id, 2);
    expect(package.name, 'باقة');
    expect(country.id, 3);
    expect(country.name, 'مصر');
  });

  test('RealtimeEventModel يقبل غياب الحقول الاختيارية', () {
    final event = RealtimeEventModel.fromJson({
      'id': 1,
      'order_num': 'O',
      'name': 'N',
      'status': false,
      'total_amount': '1',
      'country_code': 'EG',
      'created_at': 'c',
      'updated_at': 'u',
      'package': null,
      'distribution_country': null,
    });

    expect(event.changes, isNull);
    expect(event.package, isNull);
    expect(event.distributionCountry, isNull);
  });

  test('PackageModel وDistributionCountry يكتبان JSON', () {
    final package = PackageModel(id: 2, name: 'باقة');
    final country = DistributionCountry(id: 3, name: 'مصر');

    expect(package.toJson(), {'id': 2, 'name': 'باقة'});
    expect(country.toJson(), {'id': 3, 'name': 'مصر'});
  });

  test('RealtimeEventModel يقرأ الطلب والحزمة والدولة', () {
    final event = RealtimeEventModel.fromJson({
      'id': 1,
      'order_num': 'O-1',
      'name': 'أحمد',
      'status': true,
      'total_amount': '250',
      'country_code': 'EG',
      'created_at': '2026-12-18',
      'updated_at': '2026-12-18',
      'package': {'id': 2, 'name': 'باقة'},
      'distribution_country': {'id': 3, 'name': 'مصر'},
      'changes': {'x': 1},
    });

    expect(event.orderNum, 'O-1');
    expect(event.totalAmount, '250');
    expect(event.package?.name, 'باقة');
    expect(event.distributionCountry?.name, 'مصر');
    expect(event.changes?['x'], 1);
  });
}
