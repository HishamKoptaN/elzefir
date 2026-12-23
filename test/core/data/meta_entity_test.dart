import 'package:elzefir/core/data/entities/meta_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('copyWith يحدّث الحقل المعطى ويحتفظ بالباقي', () {
    final meta = MetaEntity(
      total: 30,
      totalPages: 3,
      currentPage: 1,
      perPage: 10,
      hasNextPage: true,
    );

    final updated = meta.copyWith(currentPage: 2);

    expect(updated.currentPage, 2);
    expect(updated.total, 30);
    expect(updated.totalPages, 3);
    expect(updated.perPage, 10);
    expect(updated.hasNextPage, isTrue);
  });

  test('copyWith دون قيم يعيد الحقول نفسها', () {
    final meta = MetaEntity(total: 5);

    expect(meta.copyWith().total, 5);
  });
}
