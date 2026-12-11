import 'package:elzefir/features/profile/domain/entities/profile_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_inputs/form_inputs.dart';

ProfileEntity _profile({
  String name = 'أحمد محمد علي',
  String username = 'ahmed_123',
  String phone = '01000000000',
}) {
  return ProfileEntity(
    name: GenericFormInput.dirty(value: name),
    username: UsernameFormInput.dirty(username),
    phoneNumber: GenericFormInput.dirty(value: phone),
    isValidNumber: true,
  );
}

void main() {
  test('isEdited يكتشف تغيير الاسم والمستخدم والهاتف', () {
    final original = _profile();

    expect(original.isEdited(original: original), isFalse);
    expect(
      _profile(name: 'أحمد محمد حسن').isEdited(original: original),
      isTrue,
    );
    expect(
      _profile(username: 'ahmed_456').isEdited(original: original),
      isTrue,
    );
    expect(_profile(phone: '01111111111').isEdited(original: original), isTrue);
  });

  test('canSubmit يرفض اسماً فارغاً', () {
    final original = _profile();

    expect(_profile(name: '').canSubmit(original: original), isFalse);
  });

  test('canSubmit يقبل تعديلاً صالحاً', () {
    final original = _profile();

    expect(
      _profile(name: 'أحمد محمد حسن').canSubmit(original: original),
      isTrue,
    );
  });

  test('canSubmit يرفض هاتفاً غير صحيح عند تغييره', () {
    final original = _profile();
    final updated = _profile(phone: '01111111111')
        .copyWith(isValidNumber: false);

    expect(updated.canSubmit(original: original), isFalse);
  });
}
