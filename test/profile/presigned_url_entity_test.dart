import 'package:elzefir/features/profile/domain/entities/presigned_url_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('copyWith يستبدل القيمة ويحتفظ بالباقي', () {
    final entity = PresignedUrlEntity(
      uploadUrl: 'u',
      filePath: 'p',
      contentType: 'c',
    );

    final updated = entity.copyWith(filePath: 'p2');

    expect(updated.uploadUrl, 'u');
    expect(updated.filePath, 'p2');
    expect(updated.contentType, 'c');
  });
}
