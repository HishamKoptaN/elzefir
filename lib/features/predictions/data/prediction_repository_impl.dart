import 'package:injectable/injectable.dart';

import '../domain/entities/prediction_submission.dart';
import '../domain/prediction_repository.dart';
import 'prediction_data_src.dart';

@Singleton(as: PredictionRepository)
class PredictionRepositoryImpl implements PredictionRepository {
  PredictionRepositoryImpl(this._dataSrc);

  final PredictionDataSrc _dataSrc;

  @override
  Future<void> submit(PredictionSubmission prediction) {
    return _dataSrc.submit(prediction);
  }
}
