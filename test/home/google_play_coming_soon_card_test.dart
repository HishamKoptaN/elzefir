import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/features/home/domain/entities/restaurant_info_entity.dart';
import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:elzefir/features/home/domain/use_cases/home_use_cases.dart';
import 'package:elzefir/features/home/present/widgets/app_download/google_play_coming_soon_card.dart';
import 'package:elzefir/features/home/present/widgets/footer/footer_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const comingSoonText = 'قريباً تطبيق أسماك الزفر على متجر بلاي';

class FakeHomeUseCases extends Fake implements HomeUseCases {
  @override
  Stream<WorkingHoursEntity?> watchWorkingHours() => Stream.value(null);

  @override
  Stream<RestaurantInfoEntity> watchRestaurantInfo() {
    return Stream.value(RestaurantInfoEntity.fallback);
  }
}

Widget testApp(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(360, 690),
    builder: (context, _) => MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  testWidgets('shows Google Play coming soon message and icon', (tester) async {
    await tester.pumpWidget(testApp(const GooglePlayComingSoonCard()));

    expect(find.text(comingSoonText), findsOneWidget);
    final icon = tester.widget<FaIcon>(find.byType(FaIcon));
    expect(icon.icon?.codePoint, FontAwesomeIcons.googlePlay.codePoint);
  });

  testWidgets('FooterWidget renders Google Play coming soon card', (tester) async {
    SharedPreferences.setMockInitialValues({});
    getIt.registerSingleton<HomeUseCases>(FakeHomeUseCases());
    addTearDown(() => getIt.unregister<HomeUseCases>());

    await tester.pumpWidget(
      testApp(SingleChildScrollView(child: FooterWidget(onAbout: () {}))),
    );
    await tester.pump();

    expect(find.byType(GooglePlayComingSoonCard), findsOneWidget);
    expect(find.text(comingSoonText), findsOneWidget);
  });
}
