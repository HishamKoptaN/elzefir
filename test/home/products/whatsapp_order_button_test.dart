import 'package:elzefir/features/home/present/widgets/products/card/whatsapp_order/whatsapp_order_button.dart';
import 'package:elzefir/features/products/domain/entities/product_entity.dart';
import 'package:flutter/material.dart';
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
          home: Scaffold(body: WhatsAppOrderButton(product: product)),
        );
      },
    ),
  );
}

Future<void> openAndConfirm(WidgetTester tester, String quantity) async {
  await tester.tap(find.text('الطلب عبر واتساب'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(quantity));
  await tester.pump();
  await tester.tap(find.text('تأكيد وإرسال'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('cancel closes dialog without launching', (tester) async {
    final fake = installFake();
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await tester.tap(find.text('الطلب عبر واتساب'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();

    expect(fake.launchCount, 0);
  });

  testWidgets('confirm launches wa.me with product quantity and questions', (tester) async {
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

  testWidgets('shows snackbar when WhatsApp cannot launch', (tester) async {
    installFake(launchResult: false);
    await pumpButton(tester, const ProductEntity(name: 'سلمون'));

    await openAndConfirm(tester, 'كيلو');

    expect(find.text('تعذر فتح واتساب، جرّب تاني.'), findsOneWidget);
  });
}
