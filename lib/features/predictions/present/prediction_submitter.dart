import 'package:phone_input/phone_input_package.dart';

import '../../../../core/di/dependency_injection.dart';
import '../domain/entities/predict_and_win_match.dart';
import '../domain/entities/prediction_submission.dart';
import '../domain/prediction_repository.dart';

/// نتيجة إرسال التوقع.
enum PredictionSubmitResult { sent, invalid, failed }

/// يتحقق من مدخلات التوقع ويحفظه في Firestore.
class PredictionSubmitter {
  const PredictionSubmitter();

  Future<PredictionSubmitResult> submit({
    required PredictAndWinMatch? match,
    required String name,
    required String score1,
    required String score2,
    required PhoneNumber? phone,
  }) async {
    final team1Score = int.tryParse(score1.trim());
    final team2Score = int.tryParse(score2.trim());
    if (match == null ||
        team1Score == null ||
        team2Score == null ||
        phone == null ||
        !phone.isValid(type: PhoneNumberType.mobile) ||
        name.trim().isEmpty) {
      return PredictionSubmitResult.invalid;
    }
    try {
      await getIt<PredictionRepository>().submit(
        PredictionSubmission(
          matchId: match.id,
          matchTitle: match.title,
          team1Score: team1Score,
          team2Score: team2Score,
          name: name,
          phone: '${phone.countryCode}${phone.nsn}',
        ),
      );
      return PredictionSubmitResult.sent;
    } catch (_) {
      return PredictionSubmitResult.failed;
    }
  }
}
