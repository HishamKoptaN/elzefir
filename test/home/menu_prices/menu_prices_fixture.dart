import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/cart/present/cart_cubit.dart';
import 'package:elzefir/features/categories/data/model/categories_res_model.dart';
import 'package:elzefir/features/home/present/widgets/menu_prices_section.dart';
import 'package:elzefir/features/products/data/model/product_model.dart';
import 'package:elzefir/features/products/data/model/products_page.dart';
import 'package:elzefir/features/products/domain/repo/products_repo.dart';
import 'package:elzefir/features/products/domain/use_cases/products_use_cases.dart';
import 'package:elzefir/features/products/present/blocs/bloc/products_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeProductsRepo implements ProductsRepo {
  FakeProductsRepo(this.products);
  final List<ProductModel> products;

  @override
  Future<ApiResult<List<ProductModel>>> get() async =>
      ApiResult.success(data: products);

  @override
  Future<ApiResult<ProductsPage>> getPage() async =>
      const ApiResult.success(data: null);

  @override
  Future<ApiResult<ProductsPage>> loadMore({required String cursor}) async =>
      const ApiResult.success(data: null);

  @override
  Future<ApiResult<List<ProductModel>>> getProductsMapping() async =>
      ApiResult.success(data: products);
}

const menuProducts = [
  ProductModel(
    id: 1,
    name: 'سمك بوري',
    price: '180',
    available: true,
    settlementTime: 30,
    category: CategoryModel(id: 1, name: 'أسماك'),
  ),
  ProductModel(
    id: 2,
    name: 'جمبري',
    price: '250',
    available: true,
    category: CategoryModel(id: 2, name: 'قشريات'),
  ),
  ProductModel(
    id: 3,
    name: 'غير متاح',
    price: '1',
    available: false,
    category: CategoryModel(id: 1, name: 'أسماك'),
  ),
];

/// يهيّئ قسم أسعار المنيو مع بلوك المنتجات وسلة نظيفة، ويعيد الاثنين.
Future<(ProductsBloc, CartCubit)> pumpMenuPrices(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await getIt.reset();
  final productsBloc = ProductsBloc(
    productsUseCases: ProductsUseCase(
      productsRepo: FakeProductsRepo(menuProducts),
    ),
  );
  final cart = CartCubit();
  getIt.registerSingleton<ProductsBloc>(productsBloc);
  addTearDown(() async {
    await productsBloc.close();
    await cart.close();
    await getIt.reset();
  });
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) => BlocProvider.value(
        value: cart,
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: MenuPricesSection()),
          ),
        ),
      ),
    ),
  );
  productsBloc.add(const ProductsEvent.get());
  await tester.pumpAndSettle();
  return (productsBloc, cart);
}
