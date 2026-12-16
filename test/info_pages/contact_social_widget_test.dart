import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/home/domain/entities/home_res_entity.dart';
import 'package:elzefir/features/home/domain/entities/restaurant_info_entity.dart';
import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:elzefir/features/home/domain/repo/home_repo.dart';
import 'package:elzefir/features/home/domain/use_cases/home_use_cases.dart';
import 'package:elzefir/features/info_pages/present/views/widgets/contact/contact_social_widget.dart';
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
  testWidgets('زر واتساب يفتح الرابط القادم من إعدادات الموقع', (tester) async {
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<HomeUseCases>(
      HomeUseCases(
        homeRepo: _FakeHomeRepo(
          RestaurantInfoEntity.fromFirestore(const {
            'whatsapp_url': 'https://wa.me/201000111222',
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
            body: ContactSocialWidget(
              launchUrlFn: (uri, {LaunchMode? mode}) async {
                launchedUri = uri;
                return true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('واتساب'));
    await tester.pumpAndSettle();

    expect(launchedUri.toString(), 'https://wa.me/201000111222');
  });
}
