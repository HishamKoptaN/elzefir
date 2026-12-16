import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/extensions/theme_ext.dart';
import '../../../../../core/widgets/custom_image.dart';

/// بطاقة خدمة تسوية واحدة: صورة اختيارية، الاسم والوصف، السعر، وزر الطلب.
class SettlementServiceTile extends StatelessWidget {
  const SettlementServiceTile({
    super.key,
    required this.service,
    required this.onOrder,
  });

  final Map<String, dynamic> service;
  final VoidCallback onOrder;

  @override
  Widget build(BuildContext context) {
    final image = service['image']?.toString().trim() ?? '';
    final price = '${service['price'] ?? ''} ج.م';
    return Container(
      width: .infinity,
      margin: .only(top: 6.h),
      padding: .all(8.r),
      decoration: BoxDecoration(
        color: context.colorScheme.brandCreamDark,
        borderRadius: .circular(12.r),
        border: .all(
          color: context.colorScheme.brandGold.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          Row(
            children: [
              if (image.isNotEmpty) ...[
                SizedBox(
                  width: 44.r,
                  height: 44.r,
                  child: CustomImage(
                    image: image,
                    fit: .cover,
                    borderRadius: .circular(8.r),
                  ),
                ),
                SizedBox(width: 8.w),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      service['name']?.toString() ?? '',
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: .w700,
                      ),
                    ),
                    Text(
                      service['description']?.toString() ?? '',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.slateText,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                price,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: .w900,
                  color: context.colorScheme.brandNavyDeep,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          FilledButton.icon(
            onPressed: onOrder,
            icon: const Icon(Icons.chat, size: 16),
            style: FilledButton.styleFrom(
              backgroundColor: context.colorScheme.brandGold,
              foregroundColor: context.colorScheme.brandNavyDeep,
            ),
            label: const Text('طلب الخدمة عبر الواتساب'),
          ),
        ],
      ),
    );
  }
}
