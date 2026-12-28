import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../whatsapp_order_quantity.dart';
import 'whatsapp_count_fields.dart';
import 'whatsapp_quantity_option.dart';

/// اختيار كمية الطلب: بالوزن الجاهز أو بالعدد مع وزن السمكة التقريبي.
class WhatsAppQuantityPicker extends StatefulWidget {
  const WhatsAppQuantityPicker({
    super.key,
    required this.options,
    required this.onChanged,
    this.fishDefaultWeightKg,
  });

  /// خيارات الوزن القادمة من الداشبورد أو وحدات البيع.
  final List<WhatsAppOrderQuantity> options;

  /// وزن السمكة الافتراضي؛ عند تمريره يُتاح خيار الطلب بالعدد.
  final double? fishDefaultWeightKg;

  /// يُستدعى بالكمية الجاهزة، أو `null` عند إدخال غير صالح.
  final ValueChanged<WhatsAppOrderQuantity?> onChanged;

  @override
  State<WhatsAppQuantityPicker> createState() {
    return _WhatsAppQuantityPickerState();
  }
}

class _WhatsAppQuantityPickerState extends State<WhatsAppQuantityPicker> {
  int _selectedIndex = 0;
  bool _byCount = false;

  bool get _canCount {
    return widget.fishDefaultWeightKg != null && widget.options.isNotEmpty;
  }

  void _setMode({required bool byCount}) {
    setState(() {
      _byCount = byCount;
    });
    widget.onChanged(byCount ? null : widget.options[_selectedIndex]);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        if (_canCount) ...[
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('حسب الوزن الجاهز'),
                  selected: !_byCount,
                  onSelected: (_) {
                    _setMode(byCount: false);
                  },
                ),
              ),
              Gap(8.w),
              Expanded(
                child: ChoiceChip(
                  label: const Text('بالعدد والسمكات'),
                  selected: _byCount,
                  onSelected: (_) {
                    _setMode(byCount: true);
                  },
                ),
              ),
            ],
          ),
          Gap(12.h),
        ],
        if (_byCount)
          WhatsAppCountFields(
            defaultFishWeightKg: widget.fishDefaultWeightKg ?? 0,
            onChanged: widget.onChanged,
          )
        else ...[
          const Text('اختار الكمية المطلوبة:'),
          Gap(12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final (index, quantity) in widget.options.indexed)
                WhatsAppQuantityOption(
                  key: ValueKey('whatsapp-quantity-$index'),
                  label: quantity.label,
                  selected: _selectedIndex == index,
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                    widget.onChanged(quantity);
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}
