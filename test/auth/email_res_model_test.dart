import 'package:elzefir/features/auth/sign_in/data/models/email_res_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson يقرأ البريد', () {
    final model = EmailResModel.fromJson({'email': 'a@b.com'});

    expect(model.email, 'a@b.com');
  });

  test('toJson يعيد المفتاح الأصلي', () {
    const model = EmailResModel(email: 'a@b.com');

    expect(model.toJson(), {'email': 'a@b.com'});
  });
}
