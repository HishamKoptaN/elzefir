import 'package:elzefir/features/profile/domain/entities/update_profile_req_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('copyWith يستبدل المعطى ويحتفظ بالباقي', () {
    final entity = UpdateProfileReqEntity(
      id: 7,
      name: 'أحمد',
      username: 'ahmed',
      phoneNumber: '01000000000',
      dialCode: '+20',
      isoCode: 'EG',
      avatarPath: 'a.png',
    );

    final updated = entity.copyWith(name: 'محمد', phoneNumber: '01111111111');

    expect(updated.id, 7);
    expect(updated.name, 'محمد');
    expect(updated.username, 'ahmed');
    expect(updated.phoneNumber, '01111111111');
    expect(updated.dialCode, '+20');
    expect(updated.isoCode, 'EG');
    expect(updated.avatarPath, 'a.png');
  });
}
