import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'whatsapp_order_quantity.dart';
import 'quantity/whatsapp_quantity_option.dart';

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
  int _selectedIndex = 0;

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
                for (final (index, quantity) in widget.options.indexed)
                  WhatsAppQuantityOption(
                    key: ValueKey('whatsapp-quantity-$index'),
                    label: quantity.label,
                    selected: _selectedIndex == index,
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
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
            Navigator.of(context).pop(widget.options[_selectedIndex]);
          },
          icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 16),
          label: const Text('تأكيد وإرسال'),
        ),
      ],
    );
  }
}
