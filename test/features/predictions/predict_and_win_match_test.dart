import 'package:elzefir/features/predictions/domain/entities/predict_and_win_match.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses dashboard matches and ignores incomplete rows', () {
    final matches = parsePredictAndWinMatches(
      '[{"id":"m1","team1":"الزفر","team2":"البحرية","date":"الغد 19:00"},'
      '{"id":"m2","team1":"","team2":"البحرية"}]',
    );

    expect(matches, hasLength(1));
    expect(matches.single.title, 'الزفر × البحرية');
    expect(matches.single.date, 'الغد 19:00');
  });

  test('returns empty list for invalid json', () {
    expect(parsePredictAndWinMatches('not json'), isEmpty);
  });
}
