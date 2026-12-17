import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, ElevatedButton;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/di/dependency_injection.dart';
import '../../../../../core/utils/extensions/theme_ext.dart';
import '../../../../products/data/mapper/products_mapper.dart';
import '../../../../products/present/blocs/bloc/products_bloc.dart';
import 'products_widget.dart';

/// قائمة المنتجات كجزء sliver داخل صفحة الهوم.
class ProductsSliver extends StatelessWidget {
  const ProductsSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsBloc, ProductsState>(
      bloc: getIt<ProductsBloc>(),
      builder: (context, state) {
        return state.maybeMap(
          loaded: (state) {
            final products = state.products
                ?.map((e) => e.toEntity())
                .where((p) => p.available)
                .toList() ?? [];
            final bloc = getIt<ProductsBloc>();
            return ProductsRowsSliver(
              products: products,
              hasMore: state.hasMore,
              isLoadingMore: state.isLoadingMore,
              loadMoreFailed: state.loadMoreFailed,
              onRetry: () {
                final cursor = bloc.cursor;
                if (cursor != null) {
                  bloc.add(ProductsEvent.loadMore(cursor: cursor));
                }
              },
            );
          },
          failure: (f) => const SliverToBoxAdapter(child: ProductsFailure()),
          orElse: () => SliverToBoxAdapter(
            child: Padding(
              padding: .symmetric(vertical: 40.h),
              child: const Center(child: CircularProgressIndicator()),
            ),
          ),
        );
      },
    );
  }
}

/// رسالة فشل تحميل المنتجات مع إعادة المحاولة.
class ProductsFailure extends StatelessWidget {
  const ProductsFailure({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .symmetric(vertical: 40.h, horizontal: 24.w),
      child: Center(
        child: Column(
          mainAxisSize: .min,
          children: [
            FaIcon(
              FontAwesomeIcons.wifi,
              size: 26.r,
              color: context.colorScheme.primary,
            ),
            SizedBox(height: 12.h),
            Text(
              'مش قادرين نعرض المنتجات دلوقتي',
              style: context.textTheme.titleMedium,
              textAlign: .center,
            ),
            SizedBox(height: 6.h),
            Text(
              'اتأكد من اتصالك بالإنترنت وحاول تاني.',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: .center,
            ),
            SizedBox(height: 14.h),
            ElevatedButton(
              onPressed: () {
                getIt<ProductsBloc>().add(const .getPage());
              },
              child: const Text('حاول تاني'),
            ),
          ],
        ),
      ),
    );
  }
}
