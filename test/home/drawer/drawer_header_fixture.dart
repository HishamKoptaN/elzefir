import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/home/domain/entities/home_res_entity.dart';
import 'package:elzefir/features/home/domain/entities/restaurant_info_entity.dart';
import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:elzefir/features/home/domain/repo/home_repo.dart';
import 'package:elzefir/features/home/domain/use_cases/home_use_cases.dart';
import 'package:elzefir/features/home/present/widgets/drawer/drawer_header_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeHomeRepo implements HomeRepo {
  FakeHomeRepo({required this.hours});

  final Stream<WorkingHoursEntity?> hours;

  @override
  Future<ApiResult<HomeResEntity>> get() async =>
      const ApiResult.success(data: null);

  @override
  Stream<WorkingHoursEntity?> watchWorkingHours() => hours;

  @override
  Stream<RestaurantInfoEntity> watchRestaurantInfo() =>
      Stream.value(RestaurantInfoEntity.fallback);
}

/// يهيّئ رأس الدرج مع حقن اعتماديات وهمي للاستعلام عن حالة المحل.
Future<void> pumpDrawerHeader(
  WidgetTester tester, {
  required Stream<WorkingHoursEntity?> hours,
  Widget? home,
}) async {
  await getIt.reset();
  getIt.registerSingleton<HomeUseCases>(
    HomeUseCases(homeRepo: FakeHomeRepo(hours: hours)),
  );
  addTearDown(() async {
    await getIt.reset();
  });
  final header = DrawerHeaderWidget(
    pulseAnimation: const AlwaysStoppedAnimation<double>(1),
  );
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) =>
          MaterialApp(home: home ?? Scaffold(body: header)),
    ),
  );
  await tester.pump();
}

/// حالة محل مفتوحة على مدار اليوم.
const openAllDay = WorkingHoursEntity(
  openMinutes: 0,
  closeMinutes: 1439,
  days: [1, 2, 3, 4, 5, 6, 7],
  isOpenOverride: true,
);
