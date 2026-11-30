import 'package:elzefir/features/home/present/widgets/reviews/reviews_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseReviews', () {
    test('يرجع للآراء الافتراضية عند غياب النص أو تلفه', () {
      expect(parseReviews(null).length, 6);
      expect(parseReviews(''), fallbackReviews);
      expect(parseReviews('not json'), fallbackReviews);
      expect(parseReviews('[]'), fallbackReviews);
    });

    test('يقرأ الآراء المحفوظة ويحدّها بستة', () {
      final raw = '[${List.generate(8, (i) => '{"quote":"رأي $i","name":"مستخدم $i"}').join(',')}]';
      final parsed = parseReviews(raw);
      expect(parsed.length, 6);
      expect(parsed.first.quote, 'رأي 0');
      expect(parsed.first.name, 'مستخدم 0');
    });

    test('يتجاهل العناصر الناقصة', () {
      final parsed = parseReviews('[{"quote":"رأي"},{"name":"اسم"}]');
      expect(parsed, fallbackReviews);
    });
  });
}
