import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/orders/present/blocs/orders_bloc/orders_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'orders_bloc_fixture.dart';

void main() {
  test('unit mutations update the order and the selected count', () async {
    final repo = FakeOrdersRepo()
      ..result = ApiResult.success(data: ordersRes());
    final bloc = await loadedBloc(repo);
    expect(bloc.state.mapOrNull(loaded: (s) => s)!.selectedCount, 1);

    bloc.add(
      const OrdersEvent.toggleUnit(
        orderId: 'o1',
        orderItemId: 'i1',
        unitId: 'u2',
        isSelected: true,
      ),
    );
    await pumpEventQueue();
    expect(bloc.state.mapOrNull(loaded: (s) => s)!.selectedCount, 2);

    bloc.add(
      const OrdersEvent.updateOrderLink(
        orderId: 'o1',
        orderItemId: 'i1',
        unitId: 'u1',
        documentationLink: 'https://doc',
      ),
    );
    await pumpEventQueue();
    bloc.add(
      const OrdersEvent.updateUnit(
        orderId: 'o1',
        orderItemId: 'i1',
        unitId: 'u1',
      ),
    );
    await pumpEventQueue();

    final unit = bloc.state
        .mapOrNull(loaded: (s) => s)!
        .orders!
        .single
        .sallaOrderItems!
        .single
        .units!
        .first;
    expect(unit.documentationLink, 'https://doc');
    expect(unit.isGeneratedPdf, isTrue);

    bloc.add(const OrdersEvent.toggleSelectAll(v: false));
    await pumpEventQueue();
    final loaded = bloc.state.mapOrNull(loaded: (s) => s)!;
    expect(loaded.selectAll, isFalse);
    expect(loaded.selectedCount, 0);
  });
}
