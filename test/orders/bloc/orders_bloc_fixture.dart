import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/orders/data/models/order/orders_filter_model.dart';
import 'package:elzefir/features/orders/domain/entities/orders_res_entity.dart';
import 'package:elzefir/features/orders/domain/repo/orders_repo.dart';
import 'package:elzefir/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:elzefir/features/orders/present/blocs/orders_bloc/orders_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeOrdersRepo implements OrdersRepo {
  ApiResult<OrdersResEntity> result = const ApiResult.success(data: null);
  int? lastPage;
  OrdersFilterModel? lastFilter;

  @override
  Future<ApiResult<OrdersResEntity>> getOrders({
    int? page,
    required int perPage,
    OrdersFilterModel? ordersFilter,
  }) async {
    lastPage = page;
    lastFilter = ordersFilter;
    return result;
  }
}

OrdersResEntity ordersRes() {
  return OrdersResEntity(
    orders: [
      OrderEntity(
        id: 'o1',
        sallaOrderItems: [
          SallaOrderItemEntity(
            id: 'i1',
            units: [
              UnitEntity(id: 'u1'),
              UnitEntity(id: 'u2', isSelected: false),
            ],
          ),
        ],
      ),
    ],
  );
}

Future<OrdersBloc> loadedBloc(FakeOrdersRepo repo) async {
  final bloc = OrdersBloc(OrdersUseCases(repo));
  addTearDown(bloc.close);
  bloc.add(const OrdersEvent.get(page: null, perPage: 10));
  await pumpEventQueue();
  return bloc;
}
