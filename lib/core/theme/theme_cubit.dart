import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// تطبيق مقفول على الوضع الفاتح حفاظاً على راحة العين.
/// تم إيقاف الوضع الداكن؛ التحكم المحفوظ سابقاً لا يفعّل الداكن.
@singleton
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.light);

  void setLightMode() {
    emit(ThemeMode.light);
  }

  void setDarkMode() {
    // الوضع الداكن معطّل.
    emit(ThemeMode.light);
  }

  void toggleTheme() {
    emit(ThemeMode.light);
  }
}
