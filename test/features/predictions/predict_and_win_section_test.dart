import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/features/home/domain/entities/restaurant_info_entity.dart';
import 'package:elzefir/features/home/domain/use_cases/home_use_cases.dart';
import 'package:elzefir/features/predictions/present/widgets/predict_and_win_section.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeHomeUseCases extends Fake implements HomeUseCases {
  FakeHomeUseCases(this.info);

  final RestaurantInfoEntity info;

  @override
  Stream<RestaurantInfoEntity> watchRestaurantInfo() {
    return Stream.value(info);
  }
}

Future<void> pumpSection(
  WidgetTester tester,
  RestaurantInfoEntity info,
) async {
  SharedPreferences.setMockInitialValues({});
  getIt.registerSingleton<HomeUseCases>(FakeHomeUseCases(info));
  addTearDown(() => getIt.unregister<HomeUseCases>());

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) {
        return const MaterialApp(home: Scaffold(body: PredictAndWinSection()));
      },
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('hidden by default when not enabled', (tester) async {
    await pumpSection(tester, RestaurantInfoEntity.fallback);
    expect(find.text('توقع واكسب'), findsNothing);
  });

  testWidgets('shown when enabled with matches', (tester) async {
    final info = RestaurantInfoEntity.fromFirestore({
      'predict_and_win_enabled': 'true',
      'predict_and_win_title': 'توقع واكسب',
      'predict_and_win_prize': 'وجبة لشخصين',
      'predict_and_win_matches_json':
          '[{"id":"m1","team1":"الزفر","team2":"البحرية","date":"الغد"}]',
    });
    await pumpSection(tester, info);

    expect(find.text('توقع واكسب'), findsOneWidget);
    expect(find.text('الجائزة: وجبة لشخصين'), findsOneWidget);
  });
}
