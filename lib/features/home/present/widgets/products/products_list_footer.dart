import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// تذييل قائمة المنتجات: تحميل المزيد أو فشل أو نهاية القائمة.
class ProductsListFooter extends StatelessWidget {
  const ProductsListFooter({
    super.key,
    required this.hasMore,
    required this.isLoadingMore,
    required this.loadMoreFailed,
    required this.onRetry,
  });

  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }
    if (loadMoreFailed) {
      return Column(
        mainAxisSize: .min,
        children: [
          Text(
            'تعذر تحميل المزيد من المنتجات',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 8.h),
          TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
        ],
      );
    }
    if (hasMore) return const SizedBox();
    return Text(
      'وصلت إلى نهاية المنتجات',
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}
