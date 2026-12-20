import 'package:elzefir/features/home/present/widgets/products/card/order_now/order_now_button.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class FakeUrlLauncher extends UrlLauncherPlatform {
  FakeUrlLauncher({this.launchResult = true});

  bool launchResult;
  String? launchedUrl;
  int launchCount = 0;

  @override
  LinkDelegate? get linkDelegate {
    return null;
  }

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launchCount += 1;
    launchedUrl = url;
    return launchResult;
  }
}

FakeUrlLauncher installFake({bool launchResult = true}) {
  final original = UrlLauncherPlatform.instance;
  final fake = FakeUrlLauncher(launchResult: launchResult);
  UrlLauncherPlatform.instance = fake;
  addTearDown(() {
    UrlLauncherPlatform.instance = original;
  });
  return fake;
}

Future<void> pumpButton(WidgetTester tester, ProductEntity product) async {
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(360, 690),
      builder: (context, _) {
        return MaterialApp(
          home: Scaffold(body: OrderNowButton(product: product)),
        );
      },
    ),
  );
}

Future<void> openOrderNow(WidgetTester tester) async {
  await tester.tap(find.text('اطلب الآن'));
  await tester.pumpAndSettle();
}

Future<void> openAndConfirm(WidgetTester tester, String quantity) async {
  await openOrderNow(tester);
  await tester.tap(find.text('طلب عبر واتساب'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(quantity));
  await tester.pump();
  await tester.tap(find.text('تأكيد وإرسال'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('button shows اطلب الآن instead of WhatsApp label', (
    tester,
  ) async {
    installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    expect(find.text('اطلب الآن'), findsOneWidget);
    expect(find.text('الطلب عبر واتساب'), findsNothing);
  });

  testWidgets('cancel closes choice dialog without launching', (tester) async {
    final fake = installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openOrderNow(tester);
    expect(find.text('اختار طريقة الطلب:'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(fake.launchCount, 0);
  });

  testWidgets('dismissing the choice dialog by barrier does not launch', (
    tester,
  ) async {
    final fake = installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openOrderNow(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(fake.launchCount, 0);
  });

  testWidgets('double tap opens a single choice dialog', (tester) async {
    installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await tester.tap(find.text('اطلب الآن'));
    await tester.tap(find.text('اطلب الآن'));
    await tester.pumpAndSettle();

    expect(find.text('اختار طريقة الطلب:'), findsOneWidget);
  });

  testWidgets('call choice launches tel without quantity dialog', (
    tester,
  ) async {
    final fake = installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openOrderNow(tester);
    await tester.tap(find.text('اتصال بالمطعم'));
    await tester.pumpAndSettle();

    expect(fake.launchCount, 1);
    expect(fake.launchedUrl, 'tel:01008673836');
    expect(find.text('اختار الكمية المطلوبة:'), findsNothing);
  });

  testWidgets('shows snackbar when call cannot launch', (tester) async {
    installFake(launchResult: false);
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openOrderNow(tester);
    await tester.tap(find.text('اتصال بالمطعم'));
    await tester.pumpAndSettle();

    expect(find.text('تعذر إجراء الاتصال، جرّب تاني.'), findsOneWidget);
  });

  testWidgets('cancel quantity dialog closes without launching', (
    tester,
  ) async {
    final fake = installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openOrderNow(tester);
    await tester.tap(find.text('طلب عبر واتساب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(fake.launchCount, 0);
  });

  testWidgets('confirm launches wa.me with product quantity and questions', (
    tester,
  ) async {
    final fake = installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openAndConfirm(tester, 'اتنين كيلو');

    expect(fake.launchCount, 1);
    final uri = Uri.parse(fake.launchedUrl!);
    expect(uri.host, 'wa.me');
    expect(uri.path, '/201124497981');
    final text = uri.queryParameters['text']!;
    expect(text, contains('المنتج: سلمون'));
    expect(text, contains('الكمية: اتنين كيلو'));
    expect(text, contains('ايه تقييمك؟'));
    expect(text, contains('وهل عندك اقتراحات؟'));
  });

  testWidgets('count mode sends the fish count with approximate weight', (
    tester,
  ) async {
    final fake = installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openOrderNow(tester);
    await tester.tap(find.text('طلب عبر واتساب'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('بالعدد'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '4');
    await tester.enterText(find.byType(TextField).at(1), '0.5');
    await tester.pump();

    await tester.tap(find.text('تأكيد وإرسال'));
    await tester.pumpAndSettle();

    expect(fake.launchCount, 1);
    final uri = Uri.parse(fake.launchedUrl!);
    final text = uri.queryParameters['text']!;
    expect(text, contains('4 سمكات (≈ 2 كجم)'));
  });

  testWidgets('shows snackbar when WhatsApp cannot launch', (tester) async {
    installFake(launchResult: false);
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openAndConfirm(tester, 'كيلو');

    expect(find.text('تعذر فتح واتساب، جرّب تاني.'), findsOneWidget);
  });
}
