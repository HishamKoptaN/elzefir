import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../domain/entities/prediction_submission.dart';

/// يكتب التوقعات في مجموعة `predictions` وتُحذف إدارياً بعد تسليم الجائزة.
@singleton
class PredictionDataSrc {
  PredictionDataSrc(this._firestore);

  final FirebaseFirestore _firestore;

  Future<void> submit(PredictionSubmission prediction) async {
    await _firestore.collection('predictions').add({
      ...prediction.toMap(),
      'created_at': FieldValue.serverTimestamp(),
    });
  }
}
