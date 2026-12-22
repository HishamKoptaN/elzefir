import 'package:elzefir/features/auth/sign_up/data/models/sign_up_req_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toJson يكتب المفاتيح المتوقعة من الـ API', () {
    const model = SignUpReqModel(
      name: 'أحمد',
      username: 'ahmed',
      phoneNumber: '0100',
      dialCode: '+20',
      isoCode: 'EG',
      idToken: 'token',
      fcmToken: 'fcm',
    );

    final json = model.toJson();

    expect(json['name'], 'أحمد');
    expect(json['phone_number'], '0100');
    expect(json['dial_code'], '+20');
    expect(json['iso_code'], 'EG');
    expect(json['id_token'], 'token');
    expect(json['fcm_token'], 'fcm');
  });

  test('fromJson يقرأ الحقول الأساسية', () {
    final model = SignUpReqModel.fromJson({
      'name': 'أحمد',
      'username': 'ahmed',
      'id_token': 't',
      'fcm_token': 'f',
      'phone_number': '0100',
    });

    expect(model.name, 'أحمد');
    expect(model.username, 'ahmed');
    expect(model.idToken, 't');
    expect(model.fcmToken, 'f');
    expect(model.phoneNumber, '0100');
  });

  test('fromJson يقرأ الجهاز المتداخل', () {
    final model = SignUpReqModel.fromJson({
      'name': 'أحمد',
      'username': 'ahmed',
      'id_token': 'token',
      'device': {'model': 'iPhone', 'os': 'iOS', 'device_id': 'd1'},
    });

    expect(model.device?.deviceId, 'd1');
    expect(model.device?.os, 'iOS');
  });
}
