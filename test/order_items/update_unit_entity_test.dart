import 'package:elzefir/features/order_items/domain/entities/update_unit_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_inputs/form_inputs.dart';
import 'package:formz/formz.dart';

void main() {
  test('copyWithValidation يحدّث الحقول ويحتفظ بحالة الإرسال', () {
    const entity = UpdateUnitEntity(
      formzSubmissionStatus: FormzSubmissionStatus.success,
    );

    final updated = entity.copyWithValidation(
      orderId: 1,
      orderItemId: 2,
      unitId: 3,
      documentationLink: const LinkFormInput.dirty(
        value: 'https://doc.example',
      ),
    );

    expect(updated.orderId, 1);
    expect(updated.orderItemId, 2);
    expect(updated.unitId, 3);
    expect(updated.documentationLink?.value, 'https://doc.example');
    expect(updated.formzSubmissionStatus, FormzSubmissionStatus.success);
  });

  test('isEdited يقارن رابط التوثيق بالحالي', () {
    const entity = UpdateUnitEntity(
      documentationLink: LinkFormInput.dirty(value: 'https://old.example'),
    );

    expect(entity.isEdited(documentationLink: 'https://new.example'), isTrue);
    expect(entity.isEdited(documentationLink: 'https://old.example'), isFalse);
    expect(entity.isEdited(documentationLink: null), isTrue);
  });
}
