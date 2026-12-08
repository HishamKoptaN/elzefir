import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_arabic_number/to_arabic_number.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/utils/extensions/theme_ext.dart';
import '../../../products/data/mapper/products_mapper.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../products/present/blocs/bloc/products_bloc.dart';
import '../../../cart/present/cart_cubit.dart';
import 'price_item.dart';
import 'site_text/site_text.dart';

String formatSettlementTime(int minutes) {
  if (minutes <= 0) return '';
  const prefix = 'مدة التسوية ';
  if (minutes == 1) return '${prefix}دقيقة واحدة';
  if (minutes == 2) return '${prefix}دقيقتان';
  final number = Arabic.number('$minutes');
  if (minutes <= 10) return '$prefix$number دقائق';
  return '$prefix$number دقيقة';
}

/// منيو مبسّط يعرض أسماء المنتجات وأسعارها مع بحث وتصفية حسب الفئة.
class MenuPricesSection extends StatefulWidget {
  const MenuPricesSection({super.key});

  @override
  State<MenuPricesSection> createState() => _MenuPricesSectionState();
}

class _MenuPricesSectionState extends State<MenuPricesSection> {
  final _search = TextEditingController();
  String _categoryId = 'all';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsBloc, ProductsState>(
      bloc: getIt<ProductsBloc>(),
      builder: (context, state) {
        final products = state.maybeMap(
          loaded: (l) =>
              l.products
                  ?.map((e) => e.toEntity())
                  .where((p) => p.available)
                  .toList() ??
              [],
          orElse: () => <ProductEntity>[],
        );
        if (products.isEmpty) return const SizedBox.shrink();
        final categories = <String, String>{'all': 'الكل'};
        for (final p in products) {
          final id = p.category.id;
          final name = p.category.name.trim();
          if (id != 0 && name.isNotEmpty) categories['$id'] = name;
        }
        final q = _search.text.trim().toLowerCase();
        final filtered = products.where((p) {
          final inCat =
              _categoryId == 'all' || '${p.category.id}' == _categoryId;
          if (!inCat) return false;
          if (q.isEmpty) return true;
          final name = (p.name.isEmpty ? p.title : p.name).toLowerCase();
          return name.contains(q);
        }).toList();
        return Container(
          width: .infinity,
          padding: .all(10.r),
          decoration: BoxDecoration(
            color: context.colorScheme.brandCream,
            borderRadius: .circular(16.r),
            border: .all(
              color: context.colorScheme.brandGold.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              _Header(query: _search, onChanged: (_) => setState(() {})),
              SizedBox(height: 8.h),
              _CategoryChips(
                categories: categories,
                selected: _categoryId,
                onSelect: (id) => setState(() => _categoryId = id),
              ),
              SizedBox(height: 8.h),
              Builder(
                builder: (context) {
                  final cart = context.watch<CartCubit>();
                  if (cart.state.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: .only(bottom: 8.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'السلة: ${cart.totalItems} صنف',
                            style: context.textTheme.bodySmall,
                          ),
                        ),
                        IconButton(
                          tooltip: 'حذف آخر صنف',
                          icon: const Icon(
                            Icons.remove_shopping_cart,
                            size: 16,
                          ),
                          onPressed: () =>
                              context.read<CartCubit>().removeLast(),
                        ),
                        FilledButton.icon(
                          onPressed: () => launchUrl(
                            cart.whatsAppUri,
                            mode: LaunchMode.externalApplication,
                          ),
                          icon: const Icon(Icons.chat, size: 16),
                          label: const Text('أرسل طلب واتساب'),
                        ),
                      ],
                    ),
                  );
                },
              ),
              if (filtered.isEmpty)
                Text(
                  'لا توجد نتائج مطابقة',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.slateText,
                  ),
                )
              else
                Wrap(
                  spacing: 4.w,
                  runSpacing: 4.h,
                  children: [
                    for (final p in filtered)
                      Wrap(
                        spacing: 4.w,
                        runSpacing: 2.h,
                        crossAxisAlignment: .center,
                        children: [
                          PriceItem(
                            name:
                                '${p.name.isEmpty ? p.title : p.name}${p.available ? '' : ' (نفد)'}',
                            price: p.price,
                            durationLabel: p.settlementTime > 0
                                ? formatSettlementTime(p.settlementTime)
                                : null,
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: 'إضافة للسلة',
                            icon: Icon(Icons.add_shopping_cart, size: 16.r),
                            onPressed: p.available
                                ? () => context.read<CartCubit>().addProduct(p)
                                : null,
                          ),
                        ],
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

class _Header extends StatelessWidget {
  const _Header({required this.query, required this.onChanged});
  final TextEditingController query;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.receipt_long_rounded,
          size: 14.r,
          color: context.colorScheme.brandGoldHover,
        ),
        SizedBox(width: 4.w),
        Expanded(
          child: SiteText(
            'prices_title',
            'منيو اليوم المختصر وأسعاره',
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: .w900,
              color: context.colorScheme.brandNavyDeep,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        SizedBox(
          width: 160.w,
          height: 34.h,
          child: TextField(
            controller: query,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: 'ابحث عن صنف',
              isDense: true,
              prefixIcon: Icon(Icons.search, size: 16.r),
              contentPadding: .symmetric(vertical: 8.h, horizontal: 8.w),
              border: OutlineInputBorder(borderRadius: .circular(999.r)),
            ),
            style: context.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });
  final Map<String, String> categories;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: .horizontal,
      child: Row(
        children: [
          for (final e in categories.entries)
            Padding(
              padding: .only(left: 6.w),
              child: ChoiceChip(
                label: Text(e.value),
                selected: selected == e.key,
                onSelected: (_) => onSelect(e.key),
                visualDensity: VisualDensity.compact,
              ),
            ),
        ],
      ),
    );
  }
}
