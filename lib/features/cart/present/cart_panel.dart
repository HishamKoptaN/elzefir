import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/extensions/theme_ext.dart';
import '../../../core/utils/whatsapp_number.dart';
import '../../home/present/widgets/site_text/site_text.dart';
import 'cart_cubit.dart';

const scheduledPickupMaxDays = 60;

DateTime scheduledPickupInitialDate(
  DateTime? existing, {
  required DateTime now,
}) {
  final firstDate = DateTime(now.year, now.month, now.day);
  final lastDate = now.add(const Duration(days: scheduledPickupMaxDays));
  var initialDate = existing ?? now;
  if (initialDate.isBefore(firstDate)) return firstDate;
  if (initialDate.isAfter(lastDate)) return lastDate;
  return initialDate;
}

class CartPanel extends StatelessWidget {
  const CartPanel({super.key, this.launchUrlFn});

  final Future<bool> Function(Uri, {LaunchMode mode})? launchUrlFn;

  Future<void> _pickRequestedPickupAt(BuildContext context) async {
    final cart = context.read<CartCubit>();
    final now = DateTime.now();
    final existing = cart.requestedPickupAt;
    final firstDate = DateTime(now.year, now.month, now.day);
    final lastDate = now.add(const Duration(days: scheduledPickupMaxDays));
    final date = await showDatePicker(
      context: context,
      initialDate: scheduledPickupInitialDate(existing, now: now),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(existing ?? now),
    );
    if (time == null || !context.mounted) return;

    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    if (picked.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر موعداً قادماً للاستلام')),
      );
      return;
    }
    if (picked.isAfter(lastDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر موعداً خلال 60 يوماً')),
      );
      return;
    }

    context.read<CartCubit>().setRequestedPickupAt(picked);
  }

  Future<void> _sendWhatsApp(BuildContext context) async {
    final cart = context.read<CartCubit>();
    final templates = <String, String>{};
    for (final entry in cartWhatsAppTemplateFallbacks.entries) {
      templates[entry.key] = await siteTextValue(entry.key, entry.value);
    }
    final number = await siteTextValue('whatsapp_number', defaultWhatsAppNumber);
    if (!context.mounted) return;

    final launcher = launchUrlFn ?? launchUrl;
    try {
      final launched = await launcher(
        cart.whatsAppUriWithTemplates(templates, number: number),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) _showLaunchFailure(context);
    } catch (_) {
      if (context.mounted) _showLaunchFailure(context);
    }
  }

  void _showLaunchFailure(BuildContext context) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر فتح واتساب. حاول مرة أخرى.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>();
    if (cart.state.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: .only(bottom: 8.h),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: 6.h,
        children: [
          Text(
            'السلة: ${cart.totalItems} صنف',
            style: context.textTheme.bodySmall,
          ),
          for (final item in cart.state)
            Wrap(
              spacing: 4.w,
              runSpacing: 2.h,
              crossAxisAlignment: .center,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 140.w),
                  child: Text(item.name, style: context.textTheme.bodySmall),
                ),
                IconButton(
                  tooltip: 'تقليل الكمية',
                  icon: Icon(Icons.remove, size: 16.r),
                  onPressed: () => context.read<CartCubit>().decrement(item.id),
                ),
                Text(
                  '${item.quantity}',
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: .w800,
                  ),
                ),
                IconButton(
                  tooltip: 'زيادة الكمية',
                  icon: Icon(Icons.add, size: 16.r),
                  onPressed: () => context.read<CartCubit>().increment(item.id),
                ),
                if (item.unitPrice != null)
                  Text(
                    '${formatCartNumber(item.unitPrice!)} × ${item.quantity} = ${formatCartNumber(item.unitTotal)} ج.م',
                    style: context.textTheme.bodySmall,
                  ),
              ],
            ),
          if (cart.grandTotal > 0)
            Text(
              'الإجمالي: ${formatCartNumber(cart.orderTotal)} ج.م',
              style: context.textTheme.bodySmall?.copyWith(fontWeight: .w800),
            ),
          Wrap(
            spacing: 4.w,
            runSpacing: 4.h,
            crossAxisAlignment: .center,
            children: [
              OutlinedButton.icon(
                onPressed: () => _pickRequestedPickupAt(context),
                icon: Icon(Icons.schedule, size: 16.r),
                label: Text(
                  cart.requestedPickupAt == null
                      ? 'تحديد موعد استلام'
                      : 'تغيير موعد الاستلام',
                ),
              ),
              if (cart.requestedPickupAt != null)
                TextButton(
                  onPressed: () =>
                      context.read<CartCubit>().setRequestedPickupAt(null),
                  child: const Text('بدون موعد محدد'),
                ),
            ],
          ),
          if (cart.requestedPickupAt != null)
            Text(
              'الموعد المطلوب للاستلام: '
              '${formatRequestedPickupAt(cart.requestedPickupAt!)}',
              style: context.textTheme.bodySmall,
            ),
          FilledButton.icon(
            onPressed: () async {
              await _sendWhatsApp(context);
            },
            icon: const Icon(Icons.chat, size: 16),
            label: const Text('أرسل طلب واتساب'),
          ),
        ],
      ),
    );
  }
}
