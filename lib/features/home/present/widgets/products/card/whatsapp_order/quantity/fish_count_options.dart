/// مفتاح إعداد الداشبورد لمتوسط وزن السمكة الواحدة بالكيلو.
const fishAverageWeightSettingKey = 'fish_average_weight_kg';

/// متوسط وزن السمكة الواحدة عند عدم ضبطه من الداشبورد.
const defaultFishAverageWeightKg = 0.5;

/// يقرأ متوسط وزن السمكة من إعداد الداشبورد، ويرجع الافتراضي عند الخطأ.
double fishAverageWeightFrom(String raw) {
  final normalized = raw
      .trim()
      .replaceAllMapped(
        RegExp('[٠-٩]'),
        (match) => '${match[0]!.codeUnitAt(0) - 0x0660}',
      )
      .replaceAll('٫', '.')
      .replaceAll('،', '.')
      .replaceAll(',', '.');
  final parsed = double.tryParse(normalized);
  return parsed != null && parsed > 0 ? parsed : defaultFishAverageWeightKg;
}

/// عنوان كمية الطلب بالعدد مع وزنها التقريبي، مثل: 4 سمكات (حوالي 2 كجم).
String fishCountLabel({required int count, required double totalWeightKg}) {
  return '$count ${_fishWord(count)} '
      '(حوالي ${_formatKg(totalWeightKg)} كجم)';
}

String _fishWord(int count) {
  if (count == 1) return 'سمكة';
  if (count == 2) return 'سمكتين';
  return 'سمكات';
}

String _formatKg(double value) {
  return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}
