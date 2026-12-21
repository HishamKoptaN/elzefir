import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

import '../../utils/extensions/theme_ext.dart';

/// هيكل عظمي متحرك يظهر مكان الصورة أثناء تحميلها.
class ImageSkeleton extends StatelessWidget {
  const ImageSkeleton({super.key, this.borderRadius = .zero});

  /// استدارة الحواف، وتُترك صفرًا داخل الحاويات المقصوصة أصلًا.
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Shimmer.fromColors(
      baseColor: colors.surfaceContainerHighest,
      highlightColor: colors.surfaceContainerLowest,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: borderRadius,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}
