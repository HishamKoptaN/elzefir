import 'package:elzefir/features/profile/data/models/presigned_url_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson يقرأ حقول الرفع', () {
    final model = PresignedUrlModel.fromJson({
      'upload_url': 'https://s3/put',
      'file_path': 'avatars/a.png',
      'content_type': 'image/png',
    });

    expect(model.uploadUrl, 'https://s3/put');
    expect(model.filePath, 'avatars/a.png');
    expect(model.contentType, 'image/png');
  });

  test('toJson يعيد المفاتيح الأصلية', () {
    final model = PresignedUrlModel(
      uploadUrl: 'https://s3/put',
      filePath: 'a.png',
      contentType: 'image/png',
    );

    final json = model.toJson();

    expect(json['upload_url'], 'https://s3/put');
    expect(json['file_path'], 'a.png');
    expect(json['content_type'], 'image/png');
  });

  test('fromJson يقبل الحقول الغائبة', () {
    final model = PresignedUrlModel.fromJson(const <String, dynamic>{});

    expect(model.uploadUrl, isNull);
    expect(model.filePath, isNull);
  });
}
