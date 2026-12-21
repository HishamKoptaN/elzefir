import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../utils/cloudinary_image_url.dart';
import '../utils/extensions/responsive_icon_extension.dart';
import '../utils/extensions/theme_ext.dart';
import 'image/image_skeleton.dart';

class CustomImage extends StatelessWidget {
  const CustomImage({
    super.key,
    required this.image,
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.backgroundColor,
  });

  final String image;
  final double? aspectRatio;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final Color? backgroundColor;

  bool get _isNetwork {
    return image.startsWith('http://') || image.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cacheWidth = _memCacheWidth(context, constraints.maxWidth);
        final Widget imageWidget = _isNetwork
            ? CachedNetworkImage(
                // Cloudinary يقدّم نسخة WebP مضغوطة بالعرض المطلوب.
                imageUrl: optimizedCloudinaryImageUrl(image, cacheWidth),
                fit: fit,
                memCacheWidth: cacheWidth,
                // لا نخزن الصور الأصلية كاملة على القرص: نحدّها بعرض العرض.
                maxWidthDiskCache: cacheWidth,
                fadeInDuration: const Duration(milliseconds: 200),
                fadeOutDuration: const Duration(milliseconds: 100),
                placeholder: (_, _) {
                  return _placeholder(context);
                },
                errorWidget: (_, _, _) {
                  return _errorWidget(context);
                },
              )
            : Image.asset(
                image,
                fit: fit,
                cacheWidth: cacheWidth,
                errorBuilder: (_, _, _) {
                  return _errorWidget(context);
                },
              );

        Widget content =
            ClipRRect(borderRadius: borderRadius, child: imageWidget);
        if (aspectRatio != null) {
          content = AspectRatio(aspectRatio: aspectRatio!, child: content);
        }

        return SizedBox(child: content);
      },
    );
  }

  int? _memCacheWidth(BuildContext context, double maxWidth) {
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return null;
    }
    final pixelRatio = MediaQuery.of(context).devicePixelRatio;
    return (maxWidth * pixelRatio).round();
  }

  /// هيكل عظمي هادئ بدل مؤشر متحرك ثقيل أثناء تحميل الصورة.
  Widget _placeholder(BuildContext context) {
    final color = backgroundColor;
    if (color != null) {
      return ColoredBox(color: color);
    }
    return const ImageSkeleton();
  }

  Widget _errorWidget(BuildContext context) {
    return Container(
      color:
          backgroundColor ?? context.colorScheme.surfaceContainerLowest,
      alignment: Alignment.center,
      child: Icon(Icons.broken_image_outlined, size: 34.iconRes),
    );
  }
}
