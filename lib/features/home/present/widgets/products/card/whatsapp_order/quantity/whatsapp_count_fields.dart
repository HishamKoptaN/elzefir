import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../whatsapp_order_quantity.dart';
import 'fish_count_options.dart';

/// حقول الطلب بالعدد: عدد السمك ووزن السمكة التقريبي مع معاينة الإجمالي.
class WhatsAppCountFields extends StatefulWidget {
  const WhatsAppCountFields({
    super.key,
    required this.defaultFishWeightKg,
    required this.onChanged,
  });

  /// وزن السمكة الافتراضي القادم من الداشبورد.
  final double defaultFishWeightKg;

  /// يُستدعى بالكمية الجاهزة، أو `null` عند إدخال غير صالح.
  final ValueChanged<WhatsAppOrderQuantity?> onChanged;

  @override
  State<WhatsAppCountFields> createState() => _WhatsAppCountFieldsState();
}

class _WhatsAppCountFieldsState extends State<WhatsAppCountFields> {
  late final TextEditingController _count = TextEditingController(text: '4');
  late final TextEditingController _fishWeight = TextEditingController(
    text: '${widget.defaultFishWeightKg}',
  );

  @override
  void initState() {
    super.initState();
    // الإبلاغ بعد الإطار الأول حتى لا نحدّث الأب أثناء البناء.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _notify();
    });
  }

  @override
  void dispose() {
    _count.dispose();
    _fishWeight.dispose();
    super.dispose();
  }

  int get _countValue {
    return int.tryParse(_count.text.trim()) ?? 0;
  }

  double get _fishWeightValue {
    return double.tryParse(_fishWeight.text.trim()) ?? 0;
  }

  void _notify() {
    if (_countValue <= 0 || _fishWeightValue <= 0) {
      widget.onChanged(null);
      return;
    }
    final total = _countValue * _fishWeightValue;
    widget.onChanged(
      WhatsAppOrderQuantity(
        label: fishCountLabel(count: _countValue, totalWeightKg: total),
        kilograms: total,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final valid = _countValue > 0 && _fishWeightValue > 0;
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        Row(
          children: [
            Expanded(child: _field('عدد السمك', _count)),
            Gap(8.w),
            Expanded(child: _field('وزن السمكة (كجم)', _fishWeight)),
          ],
        ),
        Gap(8.h),
        Text(
          valid
              ? 'الإجمالي التقريبي: '
                    '${fishCountLabel(count: _countValue, totalWeightKg: _countValue * _fishWeightValue)}'
              : 'أدخل عددًا ووزنًا صحيحين',
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _field(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
      ],
      decoration: InputDecoration(labelText: label, isDense: true),
      onChanged: (_) {
        setState(() {});
        _notify();
      },
    );
  }
}
