import 'package:elzefir/core/utils/cloudinary_image_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cloudinary =
      'https://res.cloudinary.com/demo/image/upload/v1/elzefir/products/fish.jpg';

  test('adds auto format and a rounded display width', () {
    final url = optimizedCloudinaryImageUrl(cloudinary, 730);

    expect(url, contains('/image/upload/f_auto,q_auto,w_800,c_limit/'));
    expect(url, endsWith('fish.jpg'));
  });

  test('keeps other hosts untouched', () {
    const other = 'https://example.com/image/upload/fish.jpg';

    expect(optimizedCloudinaryImageUrl(other, 400), other);
  });

  test('omits width when it cannot be measured', () {
    final url = optimizedCloudinaryImageUrl(cloudinary, null);

    expect(url, contains('/image/upload/f_auto,q_auto/'));
    expect(url, isNot(contains('w_')));
  });
}
