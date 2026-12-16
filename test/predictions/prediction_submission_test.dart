import 'package:elzefir/features/predictions/domain/entities/prediction_submission.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toMap يبني حقول قواعد Firestore ويقص المسافات', () {
    const submission = PredictionSubmission(
      matchId: 'm1',
      matchTitle: 'الأهلي × الزمالك',
      team1Score: 2,
      team2Score: 1,
      name: '  أحمد  ',
      phone: ' 01000000000 ',
    );

    final map = submission.toMap();

    expect(map['match_id'], 'm1');
    expect(map['match_title'], 'الأهلي × الزمالك');
    expect(map['team1_score'], 2);
    expect(map['team2_score'], 1);
    expect(map['name'], 'أحمد');
    expect(map['phone'], '01000000000');
  });
}
