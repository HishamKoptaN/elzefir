import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../features/dish_details/present/views/dish_details_view.dart';
import '../../../features/products/domain/entities/product_entity.dart';

class NavigationService {
  NavigationService._();
  static Future<T?> pushNamed<T>({
    required BuildContext context,
    required String routeName,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    return context.pushNamed<T>(
      routeName,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }

  /// تعطيل مؤقت لفتح صفحة تفاصيل المنتج من بطاقات الموقع.
  /// تُعاد الصفحة بتغيير هذه القيمة إلى true فقط.
  static const bool enableProductDetails = false;

  /// يفتح تفاصيل المنتج فوق الصفحة الحالية بدل استبدال مكدس التنقل،
  /// حتى يرجع زر الرجوع إلى نفس موضع التمرير في الصفحة الرئيسية.
  static Future<T?> pushProductDetails<T>({
    required BuildContext context,
    required ProductEntity product,
  }) async {
    if (!enableProductDetails) {
      return null;
    }
    return pushNamed<T>(
      context: context,
      routeName: DishDetailsView.routeName,
      extra: product,
    );
  }

  static void goNamed({
    required BuildContext context,
    required String routeName,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    context.goNamed(
      routeName,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }

  static void pushReplacementNamed<T>({
    required BuildContext context,
    required String routeName,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    return context.pushReplacementNamed(
      routeName,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }

  static void replaceNamed({
    required BuildContext context,
    required String routeName,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, dynamic> queryParameters = const <String, dynamic>{},
    Object? extra,
  }) {
    context.replaceNamed(
      routeName,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
      extra: extra,
    );
  }

  static Future<T?> push<T>({
    required BuildContext context,
    required String routeName,
    Object? extra,
  }) {
    return context.push<T>(routeName, extra: extra);
  }

  static void pop<T>(BuildContext context, [T? result]) {
    if (context.canPop()) {
      context.pop<T>(result);
    }
  }
}
