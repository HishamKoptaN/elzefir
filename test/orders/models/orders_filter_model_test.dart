import 'package:elzefir/features/orders/data/models/order/orders_filter_model.dart';
import 'package:elzefir/features/orders_statuses/domain/entities/order_status_entity.dart';
import 'package:elzefir/features/products/data/model/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('hasActiveFilters', () {
    test('يكون false للفلتر الفارغ', () {
      expect(const OrdersFilterModel().hasActiveFilters, isFalse);
      expect(OrdersFilterModel.empty().hasActiveFilters, isFalse);
    });

    test('يتجاهل نص بحث فارغًا أو مسافات فقط', () {
      expect(
        const OrdersFilterModel(searchQuery: '   ').hasActiveFilters,
        isFalse,
      );
    });

    test('يتفعّل مع نص بحث حقيقي', () {
      expect(
        const OrdersFilterModel(searchQuery: 'بوري').hasActiveFilters,
        isTrue,
      );
    });

    test('empty يطابق الفلتر الافتراضي', () {
      expect(OrdersFilterModel.empty(), const OrdersFilterModel());
    });

    test('copyWith يحافظ على الحقول الأخرى', () {
      final filter = const OrdersFilterModel(
        searchQuery: 'بوري',
        unifiedValueIds: [1],
      );

      final updated = filter.copyWith(unifiedValueIds: [1, 2]);

      expect(updated.searchQuery, 'بوري');
      expect(updated.unifiedValueIds, [1, 2]);
      expect(updated.hasActiveFilters, isTrue);
    });

    test('يتفعّل مع كل حقل آخر', () {
      expect(
        OrdersFilterModel(fromDate: DateTime(2026)).hasActiveFilters,
        isTrue,
      );
      expect(
        OrdersFilterModel(toDate: DateTime(2026)).hasActiveFilters,
        isTrue,
      );
      expect(
        const OrdersFilterModel(unifiedValueIds: [1]).hasActiveFilters,
        isTrue,
      );
      expect(
        const OrdersFilterModel(
          selectedStatus: OrderStatusEntity(),
        ).hasActiveFilters,
        isTrue,
      );
      expect(
        const OrdersFilterModel(product: ProductModel()).hasActiveFilters,
        isTrue,
      );
    });
  });
}
