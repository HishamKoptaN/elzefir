import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'order_now_call.dart';

/// طريقة تنفيذ الطلب التي اختارها العميل من زر «اطلب الآن».
enum OrderNowChoice { call, whatsapp }

/// ديالوج اختيار طريقة الطلب: اتصال بالمطعم أو رسالة واتساب جاهزة.
class OrderNowChoiceDialog extends StatelessWidget {
  const OrderNowChoiceDialog({
    super.key,
    this.phoneLabel = defaultOrderPhoneLabel,
  });

  /// رقم الهاتف المعروض تحت خيار الاتصال.
  final String phoneLabel;

  /// يفتح الديالوج ويعيد الاختيار، أو `null` عند الإلغاء.
  static Future<OrderNowChoice?> show(
    BuildContext context, {
    String phoneLabel = defaultOrderPhoneLabel,
  }) {
    return showDialog<OrderNowChoice>(
      context: context,
      builder: (_) {
        return OrderNowChoiceDialog(phoneLabel: phoneLabel);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return AlertDialog(
      title: Row(
        children: [
          FaIcon(FontAwesomeIcons.cartShopping, color: colors.primary, size: 20),
          Gap(10.w),
          const Text('اطلب الآن'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            const Text('اختار طريقة الطلب:'),
            Gap(12.h),
            _choiceTile(
              context,
              icon: FontAwesomeIcons.phone,
              title: 'اتصال بالمطعم',
              subtitle: phoneLabel,
              choice: .call,
            ),
            Gap(8.h),
            _choiceTile(
              context,
              icon: FontAwesomeIcons.whatsapp,
              title: 'طلب عبر واتساب',
              subtitle: 'رسالة جاهزة بالمنتج والكمية',
              choice: .whatsapp,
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
      ],
    );
  }

  Widget _choiceTile(
    BuildContext context, {
    required FaIconData icon,
    required String title,
    required String subtitle,
    required OrderNowChoice choice,
  }) {
    return ListTile(
      leading: FaIcon(icon, size: 20, color: context.colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle, textDirection: .ltr, textAlign: .right),
      onTap: () {
        Navigator.of(context).pop(choice);
      },
    );
  }
}
