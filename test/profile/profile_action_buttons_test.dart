import 'package:elzefir/core/theme/app_theme.dart';
import 'package:elzefir/features/profile/domain/entities/profile_entity.dart';
import 'package:elzefir/features/profile/present/views/widgets/contact/profile_action_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_inputs/form_inputs.dart';

ProfileEntity _profile({
  String name = 'هشام',
  String username = 'hisham123',
  String phone = '123456789',
}) {
  return ProfileEntity(
    name: GenericFormInput.dirty(value: name),
    username: UsernameFormInput.dirty(username),
    phoneNumber: GenericFormInput.dirty(value: phone),
    isValidNumber: true,
  );
}

Widget _subject({
  required ProfileEntity profile,
  required ProfileEntity? updatedProfile,
}) {
  return ScreenUtilInit(
    designSize: const Size(360, 690),
    minTextAdapt: true,
    builder: (context, _) {
      final theme = AppTheme.theme(context);
      return MaterialApp(
        theme: theme,
        home: Scaffold(
          body: ProfileActionButtons(
            profile: profile,
            updatedProfile: updatedProfile,
            isSubmitting: false,
          ),
        ),
      );
    },
  );
}

void main() {
  group('ProfileActionButtons', () {
    final original = _profile();

    testWidgets('يبقي زر الحفظ معطلاً عند تعديل غير صالح', (tester) async {
      await tester.pumpWidget(
        _subject(
          profile: original,
          updatedProfile: _profile(username: 'abc'),
        ),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));

      expect(button.onPressed, isNull);
    });

    testWidgets('يفعّل زر الحفظ عند تعديل صالح', (tester) async {
      await tester.pumpWidget(
        _subject(
          profile: original,
          updatedProfile: _profile(name: 'أحمد'),
        ),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));

      expect(button.onPressed, isNotNull);
    });

    testWidgets('يفعّل زر التعديل عند عدم وجود تعديل قائم', (tester) async {
      await tester.pumpWidget(
        _subject(profile: original, updatedProfile: null),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));

      expect(button.onPressed, isNotNull);
    });
  });
}
