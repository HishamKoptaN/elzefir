import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/auth/forgot_password/domain/repo/forgot_pass_repo.dart';
import 'package:elzefir/features/auth/forgot_password/domain/usecases/send_pass_reset_email_usecase.dart';
import 'package:elzefir/features/auth/forgot_password/present/bloc/forgot_pass_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_inputs/form_inputs.dart';
import 'package:formz/formz.dart';

class _FakeForgotPassRepo implements ForgotPassRepo {
  ApiResult<void> result = const ApiResult.success(data: null);
  String? lastEmail;

  @override
  Future<ApiResult<void>> sendPassResetEmail({required String email}) async {
    lastEmail = email;
    return result;
  }
}

void main() {
  late _FakeForgotPassRepo repo;
  late ForgotPassBloc bloc;

  setUp(() {
    repo = _FakeForgotPassRepo();
    bloc = ForgotPassBloc(SendPassResetEmailUseCase(repo));
  });

  tearDown(() => bloc.close());

  test('dataChanged with a valid email marks the form as success', () async {
    bloc.add(
      ForgotPassEvent.dataChanged(email: EmailFormInput.dirty('a@b.com')),
    );
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.formzSubmissionStatus, FormzSubmissionStatus.success);
  });

  test('dataChanged with an invalid email marks the form as failure', () async {
    bloc.add(ForgotPassEvent.dataChanged(email: EmailFormInput.dirty('bad')));
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.formzSubmissionStatus, FormzSubmissionStatus.failure);
  });

  test('sendPassResetEmail success emits success then loaded', () async {
    final states = <ForgotPassState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    bloc.add(
      ForgotPassEvent.dataChanged(email: EmailFormInput.dirty('a@b.com')),
    );
    await pumpEventQueue();

    bloc.add(const ForgotPassEvent.sendPassResetEmail());
    await pumpEventQueue();

    expect(repo.lastEmail, 'a@b.com');
    expect(states.whereType<ForgotPassSuccess>(), isNotEmpty);
    expect(bloc.state.mapOrNull(loaded: (state) => state), isNotNull);
  });

  test('sendPassResetEmail failure emits failure then loaded', () async {
    repo.result = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );
    final states = <ForgotPassState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    bloc.add(
      ForgotPassEvent.dataChanged(email: EmailFormInput.dirty('a@b.com')),
    );
    await pumpEventQueue();

    bloc.add(const ForgotPassEvent.sendPassResetEmail());
    await pumpEventQueue();

    expect(states.whereType<ForgotPassFailure>(), isNotEmpty);
    expect(bloc.state.mapOrNull(loaded: (state) => state), isNotNull);
  });
}
