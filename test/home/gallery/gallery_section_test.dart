import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/core/theme/app_theme.dart';
import 'package:elzefir/features/home/domain/entities/home_res_entity.dart';
import 'package:elzefir/features/home/domain/entities/restaurant_info_entity.dart';
import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:elzefir/features/home/domain/repo/home_repo.dart';
import 'package:elzefir/features/home/domain/use_cases/home_use_cases.dart';
import 'package:elzefir/features/home/present/widgets/gallery/gallery_indicator.dart';
import 'package:elzefir/features/home/present/widgets/gallery/gallery_item.dart';
import 'package:elzefir/features/home/present/widgets/gallery/gallery_section.dart';
import 'package:elzefir/features/home/present/widgets/gallery/gallery_slide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeHomeRepo implements HomeRepo {
  @override
  Future<ApiResult<HomeResEntity>> get() async =>
      ApiResult.success(data: HomeResEntity());

  @override
  Stream<WorkingHoursEntity?> watchWorkingHours() => Stream.value(null);

  @override
  Stream<RestaurantInfoEntity> watchRestaurantInfo() =>
      Stream.value(RestaurantInfoEntity.fallback);
}

void main() {
  setUp(() {
    getIt.registerSingleton<HomeUseCases>(
      HomeUseCases(homeRepo: _FakeHomeRepo()),
    );
  });

  tearDown(() async => getIt.reset());

  testWidgets('يظهر الصور بعناوينها بدون عنوان عام أو وصف', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(body: GallerySection()),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('معرض الصور'), findsNothing);
    expect(find.text(GalleryItem.items.first.title), findsOneWidget);
    for (final item in GalleryItem.items) {
      expect(find.text(item.caption), findsNothing);
    }
    expect(find.byType(GallerySlide), findsWidgets);
    expect(find.byType(GalleryIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
