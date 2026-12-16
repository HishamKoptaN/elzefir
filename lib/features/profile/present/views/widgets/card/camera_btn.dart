import 'package:material_ui/material_ui.dart';
import '../../../../../../core/utils/extensions/theme_ext.dart';

class CameraButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final double size;

  const CameraButton({super.key, this.onPressed, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: context.colorScheme.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: context.colorScheme.shadow.withValues(alpha: 0.25),
              offset: const Offset(0, 4),
              blurRadius: 4,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Icon(Icons.camera_alt, size: size * 0.5, color: context.colorScheme.onSurface),
      ),
    );
  }
}
