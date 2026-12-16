import 'package:elzefir/features/home/present/widgets/drawer/drawer_nav_items_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  VoidCallback? onMenuTap,
  VoidCallback? onOffersTap,
  VoidCallback? onCookingTap,
  VoidCallback? onAboutTap,
  VoidCallback? onBranchesTap,
}) {
  return tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) => MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DrawerNavItemsWidget(
              onMenuTap: onMenuTap,
              onOffersTap: onOffersTap,
              onCookingTap: onCookingTap,
              onAboutTap: onAboutTap,
              onBranchesTap: onBranchesTap,
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _tap(WidgetTester tester, String title) async {
  final target = find.text(title);
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await tester.pump();
}

void main() {
  testWidgets('يعرض كل عناصر التنقل', (tester) async {
    await _pump(tester);

    for (final title in [
      'المنيو وقائمة الطعام',
      'عروض الوجبات التوفيرية',
      'طرق التجهيز والطهي',
      'من نحن وقصتنا',
      'الفروع والتوصيل',
    ]) {
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('كل عنصر يستدعي callback الخاص به', (tester) async {
    final calls = <String>[];
    await _pump(
      tester,
      onMenuTap: () => calls.add('menu'),
      onOffersTap: () => calls.add('offers'),
      onCookingTap: () => calls.add('cooking'),
      onAboutTap: () => calls.add('about'),
      onBranchesTap: () => calls.add('branches'),
    );

    await _tap(tester, 'المنيو وقائمة الطعام');
    await _tap(tester, 'عروض الوجبات التوفيرية');
    await _tap(tester, 'طرق التجهيز والطهي');
    await _tap(tester, 'من نحن وقصتنا');
    await _tap(tester, 'الفروع والتوصيل');

    expect(calls, ['menu', 'offers', 'cooking', 'about', 'branches']);
  });
}
