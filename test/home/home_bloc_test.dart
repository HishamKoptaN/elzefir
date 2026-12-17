import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/home/domain/entities/home_res_entity.dart';
import 'package:elzefir/features/home/domain/entities/restaurant_info_entity.dart';
import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:elzefir/features/home/domain/repo/home_repo.dart';
import 'package:elzefir/features/home/domain/use_cases/home_use_cases.dart';
import 'package:elzefir/features/home/present/bloc/home_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeHomeRepo implements HomeRepo {
  ApiResult<HomeResEntity> result = ApiResult.success(data: HomeResEntity());

  @override
  Future<ApiResult<HomeResEntity>> get() async {
    return result;
  }

  @override
  Stream<RestaurantInfoEntity> watchRestaurantInfo() {
    return const Stream.empty();
  }

  @override
  Stream<WorkingHoursEntity?> watchWorkingHours() {
    return const Stream.empty();
  }
}

HomeBloc _buildBloc(_FakeHomeRepo repo) {
  return HomeBloc(homeUseCases: HomeUseCases(homeRepo: repo));
}

void main() {
  test('get success loads the home response', () async {
    final bloc = _buildBloc(_FakeHomeRepo());
    addTearDown(bloc.close);

    bloc.add(const HomeEvent.get());
    await pumpEventQueue();

    expect(bloc.state.mapOrNull(loaded: (state) => state), isNotNull);
  });

  test('get failure emits the failure state', () async {
    final repo = _FakeHomeRepo()
      ..result = ApiResult.failure(errorInfo: const ErrorInfo(message: 'boom'));
    final bloc = _buildBloc(repo);
    addTearDown(bloc.close);

    bloc.add(const HomeEvent.get());
    await pumpEventQueue();

    expect(bloc.state.mapOrNull(failure: (state) => state), isNotNull);
  });

  test('selectCategoryId updates the loaded state', () async {
    final bloc = _buildBloc(_FakeHomeRepo());
    addTearDown(bloc.close);

    bloc.add(const HomeEvent.get());
    await pumpEventQueue();
    bloc.add(const HomeEvent.selectCategoryId(id: 3));
    await pumpEventQueue();

    expect(bloc.state.mapOrNull(loaded: (state) => state)?.selectedCategoryId, 3);
  });

  test('selectCategoryId is ignored before loading', () async {
    final bloc = _buildBloc(_FakeHomeRepo());
    addTearDown(bloc.close);

    bloc.add(const HomeEvent.selectCategoryId(id: 3));
    await pumpEventQueue();

    expect(bloc.state, const HomeState.initial());
  });
}
