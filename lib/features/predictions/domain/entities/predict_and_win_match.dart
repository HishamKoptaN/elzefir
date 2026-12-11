import 'dart:convert';

/// مباراة واحدة في مسابقة «توقع واكسب» كما يحرّرها المشرف من الداشبورد.
class PredictAndWinMatch {
  const PredictAndWinMatch({
    required this.id,
    required this.team1,
    required this.team2,
    required this.date,
  });

  final String id;
  final String team1;
  final String team2;
  final String date;

  String get title => '$team1 × $team2';

  /// أول مباراة تطابق المعرّف، أو `null` إن لم توجد.
  static PredictAndWinMatch? byId(
    List<PredictAndWinMatch> matches,
    String? id,
  ) {
    for (final match in matches) {
      if (match.id == id) return match;
    }
    return null;
  }
}

/// يقرأ قائمة المباريات المحفوظة في `settings/general` ويتجاهل الصفوف الناقصة.
List<PredictAndWinMatch> parsePredictAndWinMatches(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map<String, dynamic>)
          if ((item['id']?.toString() ?? '').trim().isNotEmpty &&
              (item['team1']?.toString() ?? '').trim().isNotEmpty &&
              (item['team2']?.toString() ?? '').trim().isNotEmpty)
            PredictAndWinMatch(
              id: item['id'].toString().trim(),
              team1: item['team1'].toString().trim(),
              team2: item['team2'].toString().trim(),
              date: item['date']?.toString().trim() ?? '',
            ),
    ];
  } catch (_) {
    return const [];
  }
}
