import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../../../core/widgets/forms/custom_phone_form_field.dart';
import '../../domain/entities/predict_and_win_match.dart';

/// حقول إدخال التوقع: المباراة والنتيجة والاسم ورقم الهاتف.
class PredictionInputs extends StatelessWidget {
  const PredictionInputs({
    super.key,
    required this.matches,
    required this.selectedMatch,
    required this.onMatchChanged,
    required this.score1Controller,
    required this.score2Controller,
    required this.nameController,
    required this.onPhoneChanged,
  });

  final List<PredictAndWinMatch> matches;
  final PredictAndWinMatch? selectedMatch;
  final ValueChanged<String?> onMatchChanged;
  final TextEditingController score1Controller;
  final TextEditingController score2Controller;
  final TextEditingController nameController;
  final ValueChanged<PhoneNumber?> onPhoneChanged;

  Widget _scoreField({
    required String team,
    required TextEditingController controller,
  }) {
    return Expanded(
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        maxLength: 2,
        decoration: InputDecoration(labelText: team, counterText: ''),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 10.h,
      children: [
        DropdownButtonFormField<String>(
          initialValue: selectedMatch?.id,
          decoration: const InputDecoration(labelText: 'المباراة'),
          items: [
            for (final match in matches)
              DropdownMenuItem(
                value: match.id,
                child: Text(
                  match.date.isEmpty
                      ? match.title
                      : '${match.title} • ${match.date}',
                ),
              ),
          ],
          onChanged: onMatchChanged,
        ),
        Row(
          children: [
            _scoreField(
              team: selectedMatch?.team1 ?? '',
              controller: score1Controller,
            ),
            Gap(10.w),
            _scoreField(
              team: selectedMatch?.team2 ?? '',
              controller: score2Controller,
            ),
          ],
        ),
        TextFormField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'الاسم'),
        ),
        CustomPhoneFormField(
          defaultCountry: IsoCode.EG,
          onChanged: onPhoneChanged,
        ),
      ],
    );
  }
}
