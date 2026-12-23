import 'package:elzefir/core/data/models/country_model.dart';
import 'package:elzefir/core/data/models/device_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DeviceModel يقرأ الحقول ويكتبها بنفس المفاتيح', () {
    final model = DeviceModel.fromJson({
      'model': 'iPhone 15',
      'os': 'iOS 18',
      'device_id': 'abc',
    });

    expect(model.model, 'iPhone 15');
    expect(model.os, 'iOS 18');
    expect(model.deviceId, 'abc');
    expect(model.toJson(), {
      'model': 'iPhone 15',
      'os': 'iOS 18',
      'device_id': 'abc',
    });
  });

  test('DeviceModel يمكن قراءته من مخرج toJson', () {
    const model = DeviceModel(model: 'Pixel', os: 'Android', deviceId: 'd2');

    final round = DeviceModel.fromJson(model.toJson());

    expect(round.model, 'Pixel');
    expect(round.deviceId, 'd2');
  });

  test('DeviceModel copyWith يحتفظ بالباقي', () {
    const model = DeviceModel(model: 'Pixel', os: 'Android', deviceId: 'd1');

    final updated = model.copyWith(os: 'iOS');

    expect(updated.model, 'Pixel');
    expect(updated.os, 'iOS');
    expect(updated.deviceId, 'd1');
  });

  test('CountryModel copyWith يحدّث الحقل ويحتفظ بالباقي', () {
    const model = CountryModel(id: 1, code: 'EG');

    final updated = model.copyWith(code: 'SA');

    expect(updated.id, 1);
    expect(updated.code, 'SA');
  });

  test('DeviceModel يرفض JSON ناقص الحقول المطلوبة', () {
    expect(() => DeviceModel.fromJson(const {}), throwsA(isA<TypeError>()));
  });

  test('CountryModel يتجاهل المفاتيح غير المعروفة', () {
    final model = CountryModel.fromJson({
      'id': 1,
      'code': 'EG',
      'extra': true,
    });

    expect(model.id, 1);
    expect(model.code, 'EG');
  });

  test('CountryModel يقرأ الحقول ويقبل الغياب', () {
    final model = CountryModel.fromJson({'id': 1, 'code': 'EG'});

    expect(model.id, 1);
    expect(model.code, 'EG');

    final empty = CountryModel.fromJson(const {});
    expect(empty.id, isNull);
    expect(empty.code, isNull);
  });
}
