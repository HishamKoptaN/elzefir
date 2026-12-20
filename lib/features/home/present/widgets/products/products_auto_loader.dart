import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/di/dependency_injection.dart';
import '../../../../products/present/blocs/bloc/products_bloc.dart';

/// يحمّل الصفحة التالية تلقائياً عند اقتراب نهاية القائمة من الشاشة.
///
/// يعتمد على موضع التمرير نفسه، فيعمل مع أي قائمة صندوقية أو sliver
/// دون الحاجة إلى مفتاح على عنصر بعينه.
class ProductsAutoLoader extends StatelessWidget {
  const ProductsAutoLoader({super.key, required this.child, this.suspended});

  final Widget child;

  /// يتوقف التحميل التلقائي أثناء الانتقال البرمجي بين الأقسام، حتى لا
  /// تتغير أطوال الصفحة في منتصف الحركة.
  final ValueListenable<bool>? suspended;

  static const _triggerDistance = 200.0;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (suspended?.value ?? false) {
          return false;
        }
        if (notification is ScrollUpdateNotification) {
          _loadIfNeeded(notification.metrics);
        }
        return false;
      },
      child: child,
    );
  }

  void _loadIfNeeded(ScrollMetrics metrics) {
    final bloc = getIt<ProductsBloc>();
    if (!bloc.hasMore ||
        bloc.isLoadingMore ||
        bloc.loadMoreFailed ||
        bloc.cursor == null) {
      return;
    }
    if (metrics.pixels < metrics.maxScrollExtent - _triggerDistance) {
      return;
    }
    bloc.add(ProductsEvent.loadMore(cursor: bloc.cursor!));
  }
}
