import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/features/order_items/data/datasources/order_items_api.dart';
import 'package:elzefir/features/order_items/domain/entities/update_unit_entity.dart';
import 'package:elzefir/features/order_items/present/blocs/orders_bloc/order_items_bloc.dart';
import 'package:elzefir/features/orders/domain/repo/orders_repo.dart';
import 'package:elzefir/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:elzefir/features/orders/present/blocs/orders_bloc/orders_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_inputs/form_inputs.dart';
import 'package:formz/formz.dart';

class _FakeOrderItemsApi implements OrderItemsApi {
  int? lastId;
  Map<String, dynamic>? lastBody;
  Object? error;

  @override
  Future<void> update({
    required int id,
    required Map<String, dynamic> body,
  }) async {
    if (error != null) throw error!;
    lastId = id;
    lastBody = body;
  }
}

class _FakeOrdersRepo implements OrdersRepo {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

UpdateUnitEntity _unitWithLink(String? link) {
  return UpdateUnitEntity(
    orderId: 1,
    orderItemId: 2,
    unitId: 3,
    documentationLink: link == null
        ? null
        : LinkFormInput.dirty(value: link),
  );
}

void main() {
  late _FakeOrderItemsApi api;
  late OrdersBloc ordersBloc;
  late OrderItemsBloc bloc;

  setUp(() async {
    await getIt.reset();
    api = _FakeOrderItemsApi();
    ordersBloc = OrdersBloc(OrdersUseCases(_FakeOrdersRepo()));
    getIt.registerSingleton<OrderItemsApi>(api);
    getIt.registerSingleton<OrdersBloc>(ordersBloc);
    bloc = OrderItemsBloc();
  });

  tearDown(() async {
    await bloc.close();
    await ordersBloc.close();
    await getIt.reset();
  });

  test('dataChanged without a link keeps the form valid', () async {
    bloc.add(OrderItemsEvent.dataChanged(updateOrderItem: _unitWithLink(null)));
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.updateUnit?.formzSubmissionStatus, FormzSubmissionStatus.success);
  });

  test('dataChanged with a valid link keeps the form valid', () async {
    bloc.add(
      OrderItemsEvent.dataChanged(
        updateOrderItem: _unitWithLink('https://doc.example'),
      ),
    );
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.updateUnit?.formzSubmissionStatus, FormzSubmissionStatus.success);
  });

  test('dataChanged with an invalid link marks the form as failure', () async {
    bloc.add(
      OrderItemsEvent.dataChanged(updateOrderItem: _unitWithLink('not a link')),
    );
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.updateUnit?.formzSubmissionStatus, FormzSubmissionStatus.failure);
  });

  test('updateItem sends the unit id and the documentation link', () async {
    final states = <OrderItemsState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    bloc.add(
      OrderItemsEvent.dataChanged(
        updateOrderItem: _unitWithLink('https://doc.example'),
      ),
    );
    await pumpEventQueue();

    bloc.add(const OrderItemsEvent.updateItem());
    await pumpEventQueue();

    expect(api.lastId, 3);
    expect(api.lastBody?['documentation_link'], 'https://doc.example');
    expect(
      states.any((s) => s.maybeMap(success: (_) => true, orElse: () => false)),
      isTrue,
    );
  });

  test('updateItem reports api errors and restores loaded', () async {
    api.error = Exception('boom');
    final states = <OrderItemsState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    bloc.add(
      OrderItemsEvent.dataChanged(
        updateOrderItem: _unitWithLink('https://doc.example'),
      ),
    );
    await pumpEventQueue();

    bloc.add(const OrderItemsEvent.updateItem());
    await pumpEventQueue();

    expect(
      states.any((s) => s.maybeMap(failure: (_) => true, orElse: () => false)),
      isTrue,
    );
    expect(bloc.state.mapOrNull(loaded: (state) => state), isNotNull);
  });
}
