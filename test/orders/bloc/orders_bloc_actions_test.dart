import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/orders/data/models/order/orders_filter_model.dart';
import 'package:elzefir/features/orders/present/blocs/orders_bloc/orders_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'orders_bloc_fixture.dart';

Future<OrdersBloc> _loaded() async {
  final repo = FakeOrdersRepo()..result = ApiResult.success(data: ordersRes());
  return loadedBloc(repo);
}

void main() {
  test('get success loads orders and counts selected units', () async {
    final bloc = await _loaded();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.orders?.length, 1);
    expect(loaded?.selectedCount, isNotNull);
  });

  test('get failure emits the failure state', () async {
    final repo = FakeOrdersRepo()
      ..result = ApiResult.failure(errorInfo: const ErrorInfo(message: 'boom'));
    final bloc = await loadedBloc(repo);

    expect(bloc.state.mapOrNull(failure: (state) => state), isNotNull);
  });

  test('filter success resets to the first page', () async {
    final repo = FakeOrdersRepo()..result = ApiResult.success(data: ordersRes());
    final bloc = await loadedBloc(repo);

    bloc.add(
      const OrdersEvent.filter(ordersFilter: OrdersFilterModel(), perPage: 10),
    );
    await pumpEventQueue();

    expect(repo.lastPage, 1);
  });

  test('filter failure restores the loaded state', () async {
    final repo = FakeOrdersRepo()..result = ApiResult.success(data: ordersRes());
    final bloc = await loadedBloc(repo);
    repo.result = ApiResult.failure(errorInfo: const ErrorInfo(message: 'boom'));

    bloc.add(
      const OrdersEvent.filter(ordersFilter: OrdersFilterModel(), perPage: 10),
    );
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.orders, isNotNull);
    expect(loaded?.isSearching, isFalse);
  });

  test('toggleUnit increases the selected count', () async {
    final bloc = await _loaded();
    final before =
        bloc.state.mapOrNull(loaded: (state) => state)?.selectedCount ?? 0;

    bloc.add(
      const OrdersEvent.toggleUnit(
        orderId: 'o1',
        orderItemId: 'i1',
        unitId: 'u2',
        isSelected: true,
      ),
    );
    await pumpEventQueue();

    final after = bloc.state.mapOrNull(loaded: (state) => state)?.selectedCount;
    expect(after, before + 1);
  });

  test('updateUnit marks the unit as generated', () async {
    final bloc = await _loaded();

    bloc.add(
      const OrdersEvent.updateUnit(
        orderId: 'o1',
        orderItemId: 'i1',
        unitId: 'u1',
      ),
    );
    await pumpEventQueue();

    final unit = bloc.state
        .mapOrNull(loaded: (state) => state)
        ?.orders
        ?.single
        .sallaOrderItems
        ?.single
        .units
        ?.first;
    expect(unit?.isGeneratedPdf, isTrue);
  });

  test('updateOrderLink writes the documentation link', () async {
    final bloc = await _loaded();

    bloc.add(
      const OrdersEvent.updateOrderLink(
        orderId: 'o1',
        orderItemId: 'i1',
        unitId: 'u1',
        documentationLink: 'https://doc.example',
      ),
    );
    await pumpEventQueue();

    final unit = bloc.state
        .mapOrNull(loaded: (state) => state)
        ?.orders
        ?.single
        .sallaOrderItems
        ?.single
        .units
        ?.first;
    expect(unit?.documentationLink, 'https://doc.example');
  });

  test('toggleSelectAll selects every unit', () async {
    final bloc = await _loaded();

    bloc.add(const OrdersEvent.toggleSelectAll(v: true));
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.selectAll, isTrue);
    expect(loaded?.selectedCount, 2);
  });
}
