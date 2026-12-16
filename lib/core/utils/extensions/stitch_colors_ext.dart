import 'package:material_ui/material_ui.dart';

extension ColorSchemeStitchExt on ColorScheme {
  Color get brandNavy {
    return const Color(0xFF124370);
  }

  /// ألوان هوية Stitch: كحلي عميق + ذهبي + كريمي.
  Color get brandNavyDeep {
    return const Color(0xFF001629);
  }

  Color get brandNavyLight {
    return const Color(0xFF08253F);
  }

  Color get brandNavyCard {
    return const Color(0xFF0C2E4D);
  }

  Color get brandGold {
    return const Color(0xFFFACC15);
  }

  Color get brandGoldHover {
    return const Color(0xFFEAB308);
  }

  Color get brandSand {
    return const Color(0xFFFAF5EE);
  }

  Color get brandCream {
    return const Color(0xFFFFF7ED);
  }

  Color get brandCreamDark {
    return const Color(0xFFFFEADE);
  }

  Color get brandCoral {
    return const Color(0xFFF47A53);
  }

  Color get slateBorder {
    return const Color(0xFFF1F5F9);
  }

  Color get slateCardBg {
    return const Color(0xFFF8FAFC);
  }

  Color get slateText {
    return brightness == Brightness.dark
        ? const Color(0xFF9FB3C8)
        : const Color(0xFF64748B);
  }

  Color get statusBadgeBg {
    return const Color(0xFFEEF8F5);
  }

  Color get statusBadgeBorder {
    return const Color(0xFFA8DEC9);
  }

  Color get statusBadgeText {
    return const Color(0xFF0F766E);
  }

  Color get statusBadgeSchedule {
    return const Color(0xFF0D9488);
  }

  Color get statusDot {
    return const Color(0xFF10B981);
  }

  Color get whatsappBg {
    return const Color(0xFFECFDF5);
  }

  Color get whatsappBorder {
    return const Color(0xB2A7F3D0);
  }

  Color get whatsappTitle {
    return const Color(0xFF065F46);
  }

  Color get whatsappSubtitle {
    return const Color(0xFF047857);
  }

  Color get whatsappIconBg {
    return const Color(0xFF10B981);
  }

  Color get hotlineBg {
    return const Color(0xFFEFF6FF);
  }

  Color get hotlineBorder {
    return const Color(0xB2BFDBFE);
  }

  Color get hotlineTitle {
    return const Color(0xFF124370);
  }

  Color get hotlineSubtitle {
    return const Color(0xFF124370);
  }

  Color get hotlineIconBg {
    return const Color(0xFF124370);
  }

  Color get chefChoiceBg {
    return const Color(0xFFFFFBEB);
  }

  Color get chefChoiceBorder {
    return const Color(0xFFFDE68A);
  }

  Color get chefChoiceText {
    return const Color(0xFFD97706);
  }
}
