import 'dart:async';
import 'dart:convert';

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
import 'package:material_ui/material_ui.dart';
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

class _StreamingFakeHomeRepo extends _FakeHomeRepo {
  _StreamingFakeHomeRepo(this.infoStream);

  final Stream<RestaurantInfoEntity> infoStream;

  @override
  Stream<RestaurantInfoEntity> watchRestaurantInfo() => infoStream;
}

RestaurantInfoEntity _info(List<Map<String, String>> slides) {
  return RestaurantInfoEntity(
    name: '',
    tagline: '',
    offerTitle: '',
    offerDescription: '',
    offerPrice: '',
    offerCta: '',
    raw: {'gallery_items_json': jsonEncode(slides)},
  );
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
    expect(find.text('خبرة حقيقية في طهو الأسماك الطازجة'), findsNothing);
    expect(find.byType(GallerySlide), findsWidgets);
    expect(find.byType(GalleryIndicator), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('عند تقليل الصور يُعاد _currentIndex إلى آخر شريحة موجودة', (
    tester,
  ) async {
    List<Map<String, String>> slides(int count) {
      return [
        for (var i = 0; i < count; i++)
          {
            'image': GalleryItem.items.first.image,
            'title': 'شريحة ${i + 1}',
          },
      ];
    }

    final controller = StreamController<RestaurantInfoEntity>();
    addTearDown(controller.close);
    controller.add(_info(slides(4)));

    await getIt.reset();
    getIt.registerSingleton<HomeUseCases>(
      HomeUseCases(homeRepo: _StreamingFakeHomeRepo(controller.stream)),
    );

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

    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 600));
    var indicator = tester.widget<GalleryIndicator>(
      find.byType(GalleryIndicator),
    );
    expect(indicator.activeIndex, 1);

    controller.add(_info(slides(1)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    indicator = tester.widget<GalleryIndicator>(
      find.byType(GalleryIndicator),
    );
    expect(indicator.count, 1);
    expect(indicator.activeIndex, 0);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
