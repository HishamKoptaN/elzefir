import 'dart:convert';

/// رأي حقيقي منشور على صفحة المطعم على فيسبوك.
class CustomerReview {
  const CustomerReview({required this.quote, required this.name});

  final String quote;
  final String name;
}

/// يُستخدم عندما لا يوجد نص محفوظ من الداشبورد بعد.
const List<CustomerReview> fallbackReviews = [
  CustomerReview(quote: 'بصراحه مطعم روعة وأكله روعة', name: 'محمد محي الدين'),
  CustomerReview(quote: 'وجبات ممتازه وخدمه مميزة', name: 'Toba Gomaa'),
  CustomerReview(quote: 'الجوده عنوانها مطاعم الزفر', name: 'إتش بن حمد'),
  CustomerReview(
    quote: 'اخيرا عملت الصفحة احلى طعم',
    name: 'Om Abdelrahman Hassan',
  ),
  CustomerReview(quote: 'والله احلي طعم', name: 'يزن إيهاب'),
  CustomerReview(
    quote: 'والكلام دا كله قليل ف حق المكان كمان',
    name: 'Apo Adam',
  ),
];

List<CustomerReview> parseReviews(Object? raw) {
  if (raw is! String || raw.trim().isEmpty) {
    return fallbackReviews;
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return fallbackReviews;
    }
    final parsed = decoded
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => CustomerReview(
            quote: '${item['quote'] ?? ''}',
            name: '${item['name'] ?? ''}',
          ),
        )
        .where((review) => review.quote.isNotEmpty && review.name.isNotEmpty)
        .toList();
    return parsed.isEmpty ? fallbackReviews : parsed.take(6).toList();
  } catch (_) {
    return fallbackReviews;
  }
}
