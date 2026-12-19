import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../../core/utils/extensions/theme_ext.dart';
import '../../../../../core/widgets/custom_image.dart';

/// عارض شبه ثلاثي الأبعاد للسمكة، يتدور بالسحب ويكبر مع الوزن المختار.
class DishInteractiveFishViewer extends StatefulWidget {
  const DishInteractiveFishViewer({
    super.key,
    required this.image,
    required this.weight,
    this.methodLabel = '',
  });

  final String image;
  final double weight;
  final String methodLabel;

  @override
  State<DishInteractiveFishViewer> createState() =>
      _DishInteractiveFishViewerState();
}

class _DishInteractiveFishViewerState extends State<DishInteractiveFishViewer> {
  static const double _maxRotation = 0.45;

  double _rotation = 0;

  double get _scale {
    final weight = widget.weight.clamp(0.125, 2.0);
    return 0.72 + weight * 0.22;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      final next = _rotation + details.delta.dx / 420;
      _rotation = next.clamp(-_maxRotation, _maxRotation);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;
    // لا تتجاوز الدائرة ربع ارتفاع الشاشة حتى لا تُقطع خلف الشريط السفلي
    // على الأجهزة القصيرة.
    final size = math.min(230.r, MediaQuery.sizeOf(context).height * 0.26);

    return Column(
      children: [
        if (widget.methodLabel.isNotEmpty)
          Container(
            padding: .symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: .circular(20.r),
            ),
            child: Text(
              widget.methodLabel,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        SizedBox(height: 8.h),
        GestureDetector(
          key: const ValueKey('fish-drag-area'),
          onHorizontalDragUpdate: _onDragUpdate,
          child: Semantics(
            label: 'اسحب لتدوير السمكة',
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: .circle,
                color: colorScheme.surfaceContainer,
                border: Border.all(
                  color: colorScheme.brandGold.withValues(alpha: 0.35),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.08),
                    blurRadius: 24.r,
                    spreadRadius: 4.r,
                  ),
                ],
              ),
              child: ClipOval(
                child: Transform(
                  key: const ValueKey('fish-transform'),
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(_rotation)
                    ..multiply(Matrix4.diagonal3Values(_scale, _scale, 1)),
                  alignment: Alignment.center,
                  child: CustomImage(
                    image: widget.image,
                    fit: .cover,
                    borderRadius: .zero,
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          mainAxisSize: .min,
          children: [
            FaIcon(
              FontAwesomeIcons.arrowsRotate,
              size: 12.sp,
              color: colorScheme.primary,
            ),
            SizedBox(width: 6.w),
            Text(
              'اسحب لتدوير السمكة',
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
