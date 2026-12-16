import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/home/domain/entities/home_res_entity.dart';
import 'package:elzefir/features/home/domain/entities/restaurant_info_entity.dart';
import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:elzefir/features/home/domain/repo/home_repo.dart';
import 'package:elzefir/features/home/domain/use_cases/home_use_cases.dart';
import 'package:elzefir/features/home/present/widgets/offer_widget.dart';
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
  testWidgets('offer order sends editable whatsapp message', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<HomeUseCases>(
      HomeUseCases(
        homeRepo: _FakeHomeRepo(
          RestaurantInfoEntity.fromFirestore(const {
            'offer_whatsapp_message': 'طلب خاص من الداشبورد: {offer_title}',
            'whatsapp_number': '01055544333',
          }),
        ),
      ),
    );
    addTearDown(getIt.reset);

    Uri? launchedUri;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(800, 600),
        builder: (context, _) => MaterialApp(
          home: Scaffold(
            body: OfferWidget(
              launchUrlFn: (uri, {LaunchMode? mode}) async {
                launchedUri = uri;
                return true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(FilledButton).first);
    await tester.pumpAndSettle();

    expect(launchedUri?.host, 'wa.me');
    expect(launchedUri?.path, '/201055544333');
    expect(
      launchedUri?.queryParameters['text'],
      'طلب خاص من الداشبورد: ${RestaurantInfoEntity.fallback.offerTitle}',
    );
  });
}
