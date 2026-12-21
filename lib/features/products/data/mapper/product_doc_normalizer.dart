/// يوحّد حقول مستند المنتج القادم من فايرستور قبل تحويله إلى النموذج.
///
/// البيانات القديمة قد تخزّن السعر رقمًا بدل نص، أو الأوزان نصًا، أو
/// المعرف نصًا، فيحوّلها هذا الملف بدل أن يرمي التحويل استثناءً
/// ويُفقد المنتج كله من القائمة.
Map<String, dynamic> normalizeProductDoc(Map<String, dynamic> raw) {
  final data = Map<String, dynamic>.from(raw);
  data['id'] = toIntOrNull(data['id']);
  for (final key in const [
    'image',
    'name',
    'title',
    'description',
    'price',
    'priceUnit',
  ]) {
    data[key] = toStringOrNull(data[key]);
  }
  data['settlementTime'] = toIntOrNull(data['settlementTime']);
  data['isFeatured'] = toBoolOrNull(data['isFeatured']);
  data['isMostRequested'] = toBoolOrNull(data['isMostRequested']);
  data['available'] = toBoolOrNull(data['available']);
  data['category'] = toStringKeyMap(data['category']);
  data['cookingMethods'] = toMapList(data['cookingMethods']);
  data['availableWeights'] = toDoubleList(data['availableWeights']);
  return data;
}

/// يحوّل قيمة إلى عدد صحيح، ويقبل النص الرقمي.
int? toIntOrNull(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value == null) return null;
  return int.tryParse(value.toString().trim());
}

/// يحوّل قيمة إلى نص، ويتركها فارغة عند الغياب.
String? toStringOrNull(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  return value.toString();
}

/// يحوّل قيمة إلى منطقي، ويقبل النص والعدد.
bool? toBoolOrNull(Object? value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value == null) return null;
  final text = value.toString().trim().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}

/// يبقي الخريطة فقط إن كانت بمفاتيح نصية.
Map<String, dynamic>? toStringKeyMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    // بيانات قديمة قد تحمل مفاتيح غير نصية؛ نحولها بدل أن نرمي استثناءً.
    return value.map((key, item) => MapEntry('$key', item));
  }
  return null;
}

/// ينظّف قائمة الخرائط، ويتخطى العناصر غير الصالحة.
List<Map<String, dynamic>>? toMapList(Object? value) {
  if (value is! List) return null;
  return [
    for (final item in value)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

/// يحوّل قائمة الأوزان إلى أعداد عشرية، ويتخطى القيم غير الرقمية.
List<double>? toDoubleList(Object? value) {
  if (value is! List) return null;
  final items = <double>[];
  for (final item in value) {
    if (item is num) {
      items.add(item.toDouble());
      continue;
    }
    final parsed = double.tryParse('$item'.trim());
    if (parsed != null) items.add(parsed);
  }
  return items;
}
