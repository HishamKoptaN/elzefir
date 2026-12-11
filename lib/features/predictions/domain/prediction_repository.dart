import 'entities/prediction_submission.dart';

abstract interface class PredictionRepository {
  Future<void> submit(PredictionSubmission prediction);
}
