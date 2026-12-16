import 'package:material_ui/material_ui.dart';
import '../../utils/extensions/theme_ext.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../utils/extensions/scaled.dart';

class TableHeaderCell extends StatelessWidget {
  const TableHeaderCell({
    super.key,
    required this.text,
    this.flex = 1,
    this.fontSize = 18,
    this.fontWeight = FontWeight.w700,
    this.color,
  });
  final String text;
  final int flex;
  final double fontSize;
  final FontWeight fontWeight;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: .center,
      style: TextStyle(
        fontSize: fontSize.sp.scaled(context),
        fontWeight: fontWeight,
        color: color ?? context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
