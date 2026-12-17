import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/orders/domain/repo/orders_repo.dart';
import 'package:elzefir/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:elzefir/features/orders/present/blocs/orders_bloc/orders_bloc.dart';
import 'package:elzefir/features/orders_statuses/data/repo/orders_statuses_repo.dart';
import 'package:elzefir/features/orders_statuses/domain/entities/order_status_entity.dart';
import 'package:elzefir/features/orders_statuses/domain/use_cases/orders_statuses_use_cases.dart';
import 'package:elzefir/features/orders_statuses/present/blocs/bloc/orders_statuses_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeStatusesRepo implements OrdersStatusesRepo {
  ApiResult<List<OrderStatusEntity>> result = const ApiResult.success(
    data: <OrderStatusEntity>[],
  );

  @override
  Future<ApiResult<List<OrderStatusEntity>>> get() async {
    return result;
  }
}

class _FakeOrdersRepo implements OrdersRepo {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

void main() {
  late _FakeStatusesRepo statusesRepo;
  late OrdersBloc ordersBloc;
  late OrdersStatusesBloc bloc;

  setUp(() {
    statusesRepo = _FakeStatusesRepo();
    ordersBloc = OrdersBloc(OrdersUseCases(_FakeOrdersRepo()));
    bloc = OrdersStatusesBloc(
      ordersStatusesUseCases: OrdersStatusesUseCases(
        ordersStatusesRepo: statusesRepo,
      ),
      ordersBloc: ordersBloc,
    );
  });

  tearDown(() async {
    await bloc.close();
    await ordersBloc.close();
  });

  test('get success loads the statuses', () async {
    statusesRepo.result = ApiResult.success(
      data: [const OrderStatusEntity(name: 'جديد')],
    );

    bloc.add(const OrdersStatusesEvent.get());
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.ordersStatuses?.single.name, 'جديد');
  });

  test('get failure emits the failure state', () async {
    statusesRepo.result = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );

    bloc.add(const OrdersStatusesEvent.get());
    await pumpEventQueue();

    expect(bloc.state.mapOrNull(failure: (state) => state), isNotNull);
  });
}
