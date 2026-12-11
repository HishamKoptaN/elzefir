import 'package:cloud_firestore/cloud_firestore.dart';

/// بث مستندات خدمات التسوية مباشرة من فايرستور.
Stream<List<Map<String, dynamic>>> firestoreServicesStream() {
  return FirebaseFirestore.instance
      .collection('services')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
}

/// الخدمات المتاحة فقط مرتبة حسب حقل الترتيب.
List<Map<String, dynamic>> visibleSettlementServices(
  List<Map<String, dynamic>> services,
) {
  return services.where((service) => service['available'] != false).toList()
    ..sort(
      (a, b) => settlementServiceOrder(a).compareTo(settlementServiceOrder(b)),
    );
}

/// ترتيب الخدمة مع قراءة آمنة للقيم النصية أو الرقمية.
int settlementServiceOrder(Map<String, dynamic> service) {
  final value = service['order'];
  if (value is int) return value;
  if (value is num && value.isFinite && value == value.truncate()) {
    return value.truncate();
  }
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}
