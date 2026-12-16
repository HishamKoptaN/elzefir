import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/home/domain/entities/home_res_entity.dart';
import 'package:elzefir/features/home/domain/entities/restaurant_info_entity.dart';
import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:elzefir/features/home/domain/repo/home_repo.dart';
import 'package:elzefir/features/home/domain/use_cases/home_use_cases.dart';
import 'package:elzefir/features/home/present/widgets/drawer/drawer_quick_order_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class _FakeHomeRepo implements HomeRepo {
  _FakeHomeRepo(this.info);

  final RestaurantInfoEntity info;

  @override
  Future<ApiResult<HomeResEntity>> get() async =>
      ApiResult.success(data: HomeResEntity());

  @override
  Stream<WorkingHoursEntity?> watchWorkingHours() => Stream.value(null);

  @override
  Stream<RestaurantInfoEntity> watchRestaurantInfo() => Stream.value(info);
}

void main() {
  testWidgets('يعرض قنوات الطلب السريع وأرقامها من إعدادات الموقع', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<HomeUseCases>(
      HomeUseCases(
        homeRepo: _FakeHomeRepo(
          RestaurantInfoEntity.fromFirestore(const {
            'whatsapp_url': 'https://wa.me/201000111222',
            'whatsapp_label': '01000111222',
          }),
        ),
      ),
    );
    addTearDown(getIt.reset);

    Uri? launchedUri;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: DrawerQuickOrderWidget(
                launchUrlFn: (uri, {LaunchMode? mode}) async {
                  launchedUri = uri;
                  return true;
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الطلب السريع والمباشر'), findsOneWidget);
    expect(find.text('اطلب مباشرة واتساب'), findsOneWidget);
    expect(find.text('01000111222'), findsOneWidget);
    expect(find.text('الخط الساخن والدليفري'), findsOneWidget);
    expect(find.text('01008673836'), findsOneWidget);
    expect(find.text('إرسال'), findsOneWidget);
    expect(find.text('اتصال'), findsOneWidget);

    await tester.tap(find.text('اطلب مباشرة واتساب'));
    await tester.pumpAndSettle();

    expect(launchedUri.toString(), 'https://wa.me/201000111222');
  });
}
