import 'package:elzefir/core/data/models/device_model.dart';
import 'package:elzefir/features/auth/auth/data/models/exchange_token_req_body_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ExchangeTokenReqBodyModel يقرأ التوكنات والجهاز', () {
    final model = ExchangeTokenReqBodyModel.fromJson({
      'id_token': 'id-1',
      'fcm_token': 'fcm-1',
      'device': {'model': 'Pixel', 'os': 'Android', 'device_id': 'd1'},
    });

    expect(model.idToken, 'id-1');
    expect(model.fcmToken, 'fcm-1');
    expect(model.device?.deviceId, 'd1');
  });

  test('ExchangeTokenReqBodyModel يكتب JSON ويقبل غياب الاختياري', () {
    const model = ExchangeTokenReqBodyModel(
      idToken: 'id-2',
      device: DeviceModel(model: 'iPhone', os: 'iOS', deviceId: 'd2'),
    );

    final json = model.toJson();

    expect(json['id_token'], 'id-2');
    expect(json['fcm_token'], isNull);
    // ملاحظة: المولّد الحالي يبقي الجهاز كائنًا في toJson بدل خريطة.
    expect((json['device'] as DeviceModel).deviceId, 'd2');
  });
}
