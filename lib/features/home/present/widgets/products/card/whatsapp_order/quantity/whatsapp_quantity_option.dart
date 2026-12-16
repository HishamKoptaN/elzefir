import 'package:elzefir/core/utils/extensions/theme_ext.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// خيار وزن كبير وواضح اللمس داخل ديالوج الطلب.
class WhatsAppQuantityOption extends StatelessWidget {
  const WhatsAppQuantityOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surface,
        borderRadius: .circular(14.r),
        child: InkWell(
          key: key,
          onTap: onTap,
          borderRadius: .circular(14.r),
          child: Container(
            constraints: BoxConstraints(minHeight: 48.h),
            padding: .symmetric(horizontal: 14.w, vertical: 10.h),
            decoration: BoxDecoration(
              borderRadius: .circular(14.r),
              border: Border.all(
                color: selected ? colors.primary : colors.outlineVariant,
                width: selected ? 2 : 1,
              ),
            ),
            alignment: .center,
            child: Text(
              label,
              style: context.textTheme.labelLarge?.copyWith(
                color: selected ? colors.onPrimaryContainer : colors.onSurface,
                fontWeight: selected ? .w700 : .w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
