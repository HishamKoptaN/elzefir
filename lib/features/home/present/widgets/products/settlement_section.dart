import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/utils/extensions/theme_ext.dart';
import '../../../../products/data/mapper/products_mapper.dart';
import '../../../../products/data/model/product_model.dart';
import '../price_item.dart';
import '../site_text/site_text.dart';

/// قسم «تسوية السمك الخارجي» — منتجات الفئة 4 من Firestore، accessible
/// من الداشبورد عبر تحرير المنتجات. يظهر أسفل منيو الأسعار المختصر.
class SettlementSection extends StatelessWidget {
  const SettlementSection({super.key});

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      future: FirebaseFirestore.instance
          .collection('products')
          .where('category_id', isEqualTo: FirebaseFirestore.instance.doc('categories/4'))
          .get(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) return const SizedBox.shrink();
        final products = docs
            .map((d) => ProductModel.fromJson(Map<String, dynamic>.from(d.data())).toEntity())
            .where((p) => p.priceValue != null)
            .toList();
        if (products.isEmpty) return const SizedBox.shrink();
        return Container(
          width: .infinity,
          padding: .all(10.r),
          decoration: BoxDecoration(
            color: context.colorScheme.brandCream,
            borderRadius: .circular(16.r),
            border: .all(color: context.colorScheme.brandGold.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Row(
                mainAxisSize: .min,
                spacing: 4.w,
                children: [
                  Icon(
                    Icons.restaurant_menu_rounded,
                    size: 14.r,
                    color: context.colorScheme.brandGoldHover,
                  ),
                  SiteText(
                    'settlement_title',
                    'تسوية السمك الخارجي',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: .w900,
                      color: context.colorScheme.brandNavyDeep,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              SiteText(
                'settlement_price_note',
                'السعر للكيلو',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.slateText,
                ),
              ),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 4.w,
                runSpacing: 4.h,
                children: [
                  for (final product in products)
                    PriceItem(
                      name: product.name.isEmpty ? product.title : product.name,
                      price: product.price,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
