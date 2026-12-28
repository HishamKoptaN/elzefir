import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'quantity/whatsapp_quantity_picker.dart';
import 'whatsapp_order_quantity.dart';

/// ديالوج اختيار كمية المنتج قبل فتح واتساب.
class WhatsAppOrderDialog extends StatefulWidget {
  const WhatsAppOrderDialog({
    super.key,
    required this.options,
    this.fishDefaultWeightKg,
  });

  /// الخيارات المناسبة لوحدة بيع المنتج.
  final List<WhatsAppOrderQuantity> options;

  /// وزن السمكة الافتراضي؛ عند تمريره يُتاح الطلب بالعدد.
  final double? fishDefaultWeightKg;

  /// يفتح الديالوج ويعيد الكمية المختارة، أو `null` عند الإلغاء.
  static Future<WhatsAppOrderQuantity?> show(
    BuildContext context, {
    required List<WhatsAppOrderQuantity> options,
    double? fishDefaultWeightKg,
  }) {
    return showDialog<WhatsAppOrderQuantity>(
      context: context,
      builder: (_) {
        return WhatsAppOrderDialog(
          options: options,
          fishDefaultWeightKg: fishDefaultWeightKg,
        );
      },
    );
  }

  @override
  State<WhatsAppOrderDialog> createState() {
    return _WhatsAppOrderDialogState();
  }
}

class _WhatsAppOrderDialogState extends State<WhatsAppOrderDialog> {
  late WhatsAppOrderQuantity? _quantity = widget.options.isEmpty
      ? null
      : widget.options.first;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return AlertDialog(
      title: Row(
        children: [
          FaIcon(FontAwesomeIcons.whatsapp, color: colors.primary, size: 20),
          Gap(10.w),
          const Text('اختر طريقة وكَميّة الطلب'),
        ],
      ),
      content: SingleChildScrollView(
        child: WhatsAppQuantityPicker(
          options: widget.options,
          fishDefaultWeightKg: widget.fishDefaultWeightKg,
          onChanged: (quantity) {
            setState(() {
              _quantity = quantity;
            });
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('إلغاء'),
        ),
        FilledButton.icon(
          onPressed: _quantity == null
              ? null
              : () {
                  Navigator.of(context).pop(_quantity);
                },
          icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 16),
          label: const Text('تأكيد وإرسال'),
        ),
      ],
    );
  }
}
