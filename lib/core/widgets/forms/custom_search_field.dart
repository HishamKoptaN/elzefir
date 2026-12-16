import 'package:material_ui/material_ui.dart';
import '../../utils/extensions/theme_ext.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../responsive/responsive_extensions.dart';
import '../../utils/extensions/scaled.dart';
import 'custom_text_form_field.dart';

class CustomSearchWidget extends StatelessWidget {
  final String initialValue;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final double? width;
  final double? height;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  const CustomSearchWidget({
    super.key,
    required this.initialValue,
    this.hintText = 'بحث...',
    this.onChanged,
    this.onClear,
    this.width,
    this.height,
    this.prefixIcon,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height ?? 50.h.scaled(context),
      width: context.responsive(
        mobile: width ?? double.infinity,
        tablet: (width ?? 700.w) * 1.3,
        desktop: (width ?? 700.w) * 1.5,
      ),
      child: CustomTextFormField(
        initialValue: initialValue,
        onChanged: onChanged,
        decoration: InputDecoration(
          filled: true,
          fillColor: context.colorScheme.surface,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 12.w.scaled(context),
            vertical: 0,
          ),
          hintText: hintText,
          hintStyle: TextStyle(
            fontSize: 16.sp.scaled(context),
            color: context.colorScheme.onSurfaceVariant,
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: context.colorScheme.outlineVariant,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: context.colorScheme.primary,
              width: 1,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: context.colorScheme.error,
              width: 1,
            ),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: context.colorScheme.outlineVariant,
              width: 1,
            ),
          ),
          prefixIcon:
              prefixIcon ??
              Icon(
                Icons.search,
                size: context.responsive(
                  mobile: 80.r.scaled(context),
                  tablet: 35.r.scaled(context),
                  desktop: 35.r.scaled(context),
                ),

                color: context.colorScheme.onSurfaceVariant,
              ),
          suffixIcon:
              suffixIcon ??
              (initialValue.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear,
                        size: context.responsive(
                          mobile: 80.r.scaled(context),
                          tablet: 35.r.scaled(context),
                          desktop: 35.r.scaled(context),
                        ),
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                      onPressed: onClear,
                    )
                  : null),
        ),
      ),
    );
  }
}
