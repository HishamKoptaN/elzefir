import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/orders/data/models/order/orders_filter_model.dart';
import 'package:elzefir/features/orders/domain/entities/orders_res_entity.dart';
import 'package:elzefir/features/orders/present/blocs/orders_bloc/orders_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'orders_bloc_fixture.dart';

void main() {
  test('filter reloads page one with the given filter', () async {
    final repo = FakeOrdersRepo()
      ..result = ApiResult.success(data: ordersRes());
    final bloc = await loadedBloc(repo);

    const filter = OrdersFilterModel(searchQuery: 'بوري');
    repo.result = ApiResult.success(
      data: OrdersResEntity(orders: [const OrderEntity(id: 'o2')]),
    );
    bloc.add(const OrdersEvent.filter(ordersFilter: filter, perPage: 10));
    await pumpEventQueue();

    expect(repo.lastPage, 1);
    expect(repo.lastFilter?.searchQuery, 'بوري');
    final loaded = bloc.state.mapOrNull(loaded: (s) => s)!;
    expect(loaded.orders!.single.id, 'o2');
    expect(loaded.isSearching, isFalse);
    expect(loaded.ordersFilter, filter);
  });
}
