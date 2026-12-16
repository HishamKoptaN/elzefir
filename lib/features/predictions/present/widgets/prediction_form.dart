import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:phone_input/phone_input_package.dart';

import '../../domain/entities/predict_and_win_match.dart';
import '../prediction_submitter.dart';
import 'prediction_inputs.dart';

/// نموذج إرسال التوقع وحفظه مؤقتاً في Firestore.
class PredictionForm extends StatefulWidget {
  const PredictionForm({super.key, required this.matches});

  final List<PredictAndWinMatch> matches;

  @override
  State<PredictionForm> createState() {
    return _PredictionFormState();
  }
}

class _PredictionFormState extends State<PredictionForm> {
  final _nameController = TextEditingController();
  final _score1Controller = TextEditingController();
  final _score2Controller = TextEditingController();
  late String? _matchId = widget.matches.first.id;
  PhoneNumber? _phone;
  bool _sending = false;

  @override
  void dispose() {
    _nameController.dispose();
    _score1Controller.dispose();
    _score2Controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _sending = true;
    });
    final result = await const PredictionSubmitter().submit(
      match: PredictAndWinMatch.byId(widget.matches, _matchId),
      name: _nameController.text,
      score1: _score1Controller.text,
      score2: _score2Controller.text,
      phone: _phone,
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
    });
    switch (result) {
      case .invalid:
        _showMessage('املأ الاسم ورقم الهاتف والنتيجة المتوقعة');
      case .failed:
        _showMessage('تعذر إرسال التوقع، حاول مرة أخرى');
      case .sent:
        _score1Controller.clear();
        _score2Controller.clear();
        _showMessage('تم إرسال توقعك، بالتوفيق!');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 10.h,
      children: [
        PredictionInputs(
          matches: widget.matches,
          selectedMatch: PredictAndWinMatch.byId(widget.matches, _matchId),
          onMatchChanged: (value) {
            setState(() {
              _matchId = value;
            });
          },
          score1Controller: _score1Controller,
          score2Controller: _score2Controller,
          nameController: _nameController,
          onPhoneChanged: (value) {
            _phone = value;
          },
        ),
        FilledButton.icon(
          onPressed: _sending ? null : _submit,
          icon: const Icon(Icons.send_rounded),
          label: Text(_sending ? 'جارٍ الإرسال...' : 'أرسل توقعك'),
        ),
      ],
    );
  }
}
