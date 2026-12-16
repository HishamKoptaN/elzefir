import 'package:material_ui/material_ui.dart';

import '../../../../../../core/utils/extensions/theme_ext.dart';
import '../../site_text/site_text.dart';

class LandingHeroHeadline extends StatelessWidget {
  const LandingHeroHeadline({
    super.key,
    required this.context,
    required this.colors,
  });

  final BuildContext context;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final theme = context.textTheme;

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: SiteText(
        'hero_eyebrow_tagline',
        'جودة عالية بأسعار اقتصادية',
        maxLines: 1,
        style: theme.displaySmall?.copyWith(
          color: colors.onPrimary,
          fontWeight: .w600,
          height: 1.1,
        ),
      ),
    );
  }
}
