/// توقع واحد يُحفظ مؤقتاً في مجموعة `predictions` حتى تسليم الجائزة.
class PredictionSubmission {
  const PredictionSubmission({
    required this.matchId,
    required this.matchTitle,
    required this.team1Score,
    required this.team2Score,
    required this.name,
    required this.phone,
  });

  final String matchId;
  final String matchTitle;
  final int team1Score;
  final int team2Score;
  final String name;
  final String phone;

  /// الحقول المطابقة لقواعد Firestore في مجموعة `predictions`.
  Map<String, Object> toMap() {
    return {
      'match_id': matchId,
      'match_title': matchTitle,
      'team1_score': team1Score,
      'team2_score': team2Score,
      'name': name.trim(),
      'phone': phone.trim(),
    };
  }
}
