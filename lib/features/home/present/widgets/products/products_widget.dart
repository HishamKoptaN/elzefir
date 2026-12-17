import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../products/domain/entities/product_entity.dart';
import 'product_card.dart';
import 'products_list_footer.dart';

/// صفوف المنتجات داخل قائمة sliver.
///
/// كل صف يعرض من عمود واحد إلى ثلاثة كروت حسب العرض، فتُبنى البطاقات
/// عند ظهورها فقط ويبقى ارتفاع كل بطاقة طبيعياً بلا قص.
class ProductsRowsSliver extends StatelessWidget {
  const ProductsRowsSliver({
    super.key,
    required this.products,
    required this.hasMore,
    required this.isLoadingMore,
    required this.loadMoreFailed,
    required this.onRetry,
  });

  final List<ProductEntity> products;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = switch (constraints.crossAxisExtent) {
          < 600 => 1,
          < 1024 => 2,
          _ => 3,
        };
        final spacing = 14.w;
        final rows = (products.length / columns).ceil();
        final showFooter =
            isLoadingMore || loadMoreFailed || (!hasMore && products.isNotEmpty);
        return SliverPadding(
          padding: .symmetric(vertical: 16.h),
          sliver: SliverList.builder(
            itemCount: rows + (showFooter ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= rows) {
                return ProductsListFooter(
                  hasMore: hasMore,
                  isLoadingMore: isLoadingMore,
                  loadMoreFailed: loadMoreFailed,
                  onRetry: onRetry,
                );
              }
              return _row(index, columns: columns, spacing: spacing);
            },
          ),
        );
      },
    );
  }

  Widget _row(int index, {required int columns, required double spacing}) {
    final row = products.skip(index * columns).take(columns).toList();
    return Padding(
      padding: .only(bottom: spacing),
      child: Row(
        crossAxisAlignment: .start,
        children: [
          for (var i = 0; i < columns; i++) ...[
            if (i > 0) SizedBox(width: spacing),
            Expanded(
              child: i < row.length
                  ? RepaintBoundary(child: ProductCard(product: row[i]))
                  : const SizedBox(),
            ),
          ],
        ],
      ),
    );
  }
}
