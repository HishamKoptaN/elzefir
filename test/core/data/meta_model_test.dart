import 'package:elzefir/core/data/models/meta.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson يقرأ كل حقول الترقيم', () {
    final meta = MetaModel.fromJson({
      'total': 42,
      'total_pages': 4,
      'current_page': 2,
      'per_page': 12,
      'has_next_page': true,
      'has_previous_page': false,
    });

    expect(meta.total, 42);
    expect(meta.totalPages, 4);
    expect(meta.currentPage, 2);
    expect(meta.perPage, 12);
    expect(meta.hasNextPage, isTrue);
    expect(meta.hasPreviousPage, isFalse);
  });

  test('toJson يعيد المفاتيح الأصلية ويمكن قراءتها مجددًا', () {
    final meta = MetaModel(total: 3, currentPage: 1, hasNextPage: false);

    final json = meta.toJson();

    expect(json['total'], 3);
    expect(json['current_page'], 1);
    expect(json['has_next_page'], isFalse);
    expect(MetaModel.fromJson(json).total, 3);
  });

  test('fromJson يقبل الكائن الفارغ', () {
    final meta = MetaModel.fromJson(const <String, dynamic>{});

    expect(meta.total, isNull);
    expect(meta.currentPage, isNull);
    expect(meta.hasNextPage, isNull);
  });
}
