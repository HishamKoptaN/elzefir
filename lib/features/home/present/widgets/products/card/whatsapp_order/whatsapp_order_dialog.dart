import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'whatsapp_order_quantity.dart';

/// ديالوج اختيار كمية المنتج قبل فتح واتساب.
class WhatsAppOrderDialog extends StatefulWidget {
  const WhatsAppOrderDialog({super.key, required this.options});

  /// الخيارات المناسبة لوحدة بيع المنتج.
  final List<WhatsAppOrderQuantity> options;

  /// يفتح الديالوج ويعيد الكمية المختارة، أو `null` عند الإلغاء.
  static Future<WhatsAppOrderQuantity?> show(
    BuildContext context, {
    required List<WhatsAppOrderQuantity> options,
  }) {
    return showDialog<WhatsAppOrderQuantity>(
      context: context,
      builder: (_) {
        return WhatsAppOrderDialog(options: options);
      },
    );
  }

  @override
  State<WhatsAppOrderDialog> createState() {
    return _WhatsAppOrderDialogState();
  }
}

class _WhatsAppOrderDialogState extends State<WhatsAppOrderDialog> {
  late WhatsAppOrderQuantity _selected = widget.options.first;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return AlertDialog(
      title: Row(
        children: [
          FaIcon(FontAwesomeIcons.whatsapp, color: colors.primary, size: 20),
          Gap(10.w),
          const Text('الطلب عبر واتساب'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            const Text('اختار الكمية المطلوبة:'),
            Gap(12.h),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final quantity in widget.options)
                  ChoiceChip(
                    label: Text(quantity.label),
                    selected: _selected == quantity,
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() {
                        _selected = quantity;
                      });
                    },
                  ),
              ],
            ),
          ],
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
          onPressed: () {
            Navigator.of(context).pop(_selected);
          },
          icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 16),
          label: const Text('تأكيد وإرسال'),
        ),
      ],
    );
  }
}
