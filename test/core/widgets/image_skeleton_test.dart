import 'package:elzefir/core/widgets/image/image_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  testWidgets('يعرض تأثير اللمعان أثناء التحميل', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SizedBox(width: 120, height: 120, child: ImageSkeleton()),
      ),
    );

    expect(find.byType(Shimmer), findsOneWidget);
  });
}
