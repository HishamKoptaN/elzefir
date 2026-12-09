import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/orders/data/models/order/orders_filter_model.dart';
import 'package:elzefir/features/orders/domain/entities/orders_res_entity.dart';
import 'package:elzefir/features/orders/domain/repo/orders_repo.dart';
import 'package:elzefir/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:elzefir/features/orders/present/blocs/orders_bloc/orders_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepo implements OrdersRepo {
  _FakeRepo(this.result);
  ApiResult<OrdersResEntity> result;
  int? lastPage;
  int? lastPerPage;

  @override
  Future<ApiResult<OrdersResEntity>> getOrders({
    int? page,
    required int perPage,
    OrdersFilterModel? ordersFilter,
  }) async {
    lastPage = page;
    lastPerPage = perPage;
    return result;
  }
}

void main() {
  test('first get loads page one and counts selected units', () async {
    final repo = _FakeRepo(
      ApiResult.success(
        data: OrdersResEntity(
          orders: [
            OrderEntity(
              id: 'o1',
              sallaOrderItems: [
                SallaOrderItemEntity(
                  units: [
                    UnitEntity(id: 'u1'),
                    UnitEntity(id: 'u2', isSelected: false),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
    final bloc = OrdersBloc(OrdersUseCases(repo));
    addTearDown(bloc.close);

    bloc.add(const OrdersEvent.get(page: 5, perPage: 10));
    await pumpEventQueue();

    expect(repo.lastPage, 1);
    expect(repo.lastPerPage, 10);
    final loaded = bloc.state.mapOrNull(loaded: (s) => s);
    expect(loaded, isNotNull);
    expect(loaded!.orders!.single.id, 'o1');
    expect(loaded.selectedCount, 1);
  });

  test('first get emits failure when the repo fails', () async {
    final repo = _FakeRepo(
      ApiResult.failure(errorInfo: const ErrorInfo(message: 'boom')),
    );
    final bloc = OrdersBloc(OrdersUseCases(repo));
    addTearDown(bloc.close);

    bloc.add(const OrdersEvent.get(page: null, perPage: 10));
    await pumpEventQueue();

    final failure = bloc.state.mapOrNull(failure: (s) => s);
    expect(failure, isNotNull);
    expect(failure!.apiErrorModel.message, 'boom');
  });
}
