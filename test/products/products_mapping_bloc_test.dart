import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/products/data/model/product_model.dart';
import 'package:elzefir/features/products/domain/repo/products_repo.dart';
import 'package:elzefir/features/products/domain/use_cases/products_use_cases.dart';
import 'package:elzefir/features/products/present/blocs/products_mapping_bloc/products_mapping_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeProductsRepo implements ProductsRepo {
  ApiResult<List<ProductModel>> result = const ApiResult.success(
    data: <ProductModel>[],
  );
  int calls = 0;

  @override
  Future<ApiResult<List<ProductModel>>> getProductsMapping() async {
    calls++;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

ProductsMappingBloc _bloc(_FakeProductsRepo repo) {
  final bloc = ProductsMappingBloc(
    productsUseCases: ProductsUseCase(productsRepo: repo),
  );
  addTearDown(bloc.close);
  return bloc;
}

void main() {
  test('get success emits the mapped products', () async {
    final repo = _FakeProductsRepo()
      ..result = ApiResult.success(
        data: [const ProductModel(name: 'سلمون')],
      );
    final bloc = _bloc(repo);

    bloc.add(const ProductsMappingEvent.get());
    await pumpEventQueue();

    expect(repo.calls, 1);
    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.products.single.name, 'سلمون');
  });

  test('get failure emits the failure state', () async {
    final repo = _FakeProductsRepo()
      ..result = ApiResult.failure(
        errorInfo: const ErrorInfo(message: 'boom'),
      );
    final bloc = _bloc(repo);

    bloc.add(const ProductsMappingEvent.get());
    await pumpEventQueue();

    expect(bloc.state.mapOrNull(failure: (state) => state), isNotNull);
  });
}
