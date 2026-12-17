import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// زر إجراء رئيسي بهوية التطبيق: تدرج كحلي، لمسة ذهبية، وظل خفيف.
class PrimaryCtaButton extends StatelessWidget {
  const PrimaryCtaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// نص الزر الظاهر للعميل.
  final String label;

  /// يُنفَّذ عند الضغط.
  final VoidCallback onPressed;

  /// أيقونة اختيارية داخل دائرة ذهبية.
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final radius = BorderRadius.circular(14.r);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: colors.brandNavy.withValues(alpha: 0.18),
            blurRadius: 12.r,
            offset: Offset(0, 6.h),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              colors: [colors.brandNavy, colors.brandNavyLight],
            ),
            border: Border.all(
              color: colors.brandGold.withValues(alpha: 0.35),
            ),
          ),
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: .symmetric(horizontal: 14.w, vertical: 10.h),
              child: Row(
                children: [
                  if (icon != null)
                    Container(
                      padding: .all(6.r),
                      decoration: BoxDecoration(
                        color: colors.brandGold,
                        shape: .circle,
                      ),
                      child: IconTheme(
                        data: IconThemeData(
                          size: 14.r,
                          color: colors.brandNavyDeep,
                        ),
                        child: icon!,
                      ),
                    ),
                  if (icon != null) Gap(10.w),
                  Expanded(
                    child: Text(
                      label,
                      textAlign: .center,
                      style: context.textTheme.labelLarge?.copyWith(
                        color: colors.brandSand,
                        fontWeight: .w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
