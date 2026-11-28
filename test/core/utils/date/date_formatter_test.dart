import 'package:elzefir/core/utils/date/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('ar', null);
  });

  group('formatDate', () {
    test('القيمة الفارغة والنوع غير المعروف لا يسببان خطأ', () {
      expect(formatDate(dateTime: null), '');
      expect(formatDate(dateTime: 42), '42');
    });

    test('النص غير القابل للتحليل يُعاد كما هو', () {
      expect(formatDate(dateTime: 'not-a-date'), 'not-a-date');
    });

    test('التاريخ القريب يُعرض بالعربية والتاريخ البعيد رقمياً', () {
      final near = DateTime.now().add(const Duration(days: 2));
      final far = DateTime.now().subtract(const Duration(days: 60));

      expect(formatDate(dateTime: near), contains(near.day.toString()));
      expect(formatDate(dateTime: far), matches(RegExp(r'^\d+/\d+/\d+$')));
    });

    test('صيغة الشهر دون سنة تُكمل بالسنة الحالية', () {
      final result = formatDate(dateTime: '01-02');
      expect(result, contains(DateTime.now().year.toString()));
    });
  });
}
