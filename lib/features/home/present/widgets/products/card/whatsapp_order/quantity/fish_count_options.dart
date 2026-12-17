import '../whatsapp_order_quantity.dart';

/// مفتاح إعداد الداشبورد لمتوسط وزن السمكة الواحدة بالكيلو.
const fishAverageWeightSettingKey = 'fish_average_weight_kg';

/// متوسط وزن السمكة الواحدة عند عدم ضبطه من الداشبورد.
const defaultFishAverageWeightKg = 0.5;

/// أعداد السمك المتاحة للطلب بالعدد.
const fishCountOptions = <int>[1, 2, 4];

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

/// خيارات طلب السمك بالعدد مع الوزن التقريبي لكل خيار.
List<WhatsAppOrderQuantity> fishCountQuantities({
  required double averageWeightKg,
  List<int> counts = fishCountOptions,
}) {
  if (averageWeightKg <= 0) return const [];
  return [
    for (final count in counts)
      WhatsAppOrderQuantity(
        label:
            '$count ${_fishWord(count)} '
            '(≈ ${_formatKg(count * averageWeightKg)} كجم)',
        kilograms: double.parse(
          (count * averageWeightKg).toStringAsFixed(3),
        ),
      ),
  ];
}

String _fishWord(int count) {
  if (count == 1) return 'سمكة';
  if (count == 2) return 'سمكتين';
  return 'سمكات';
}

String _formatKg(double value) {
  return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}
