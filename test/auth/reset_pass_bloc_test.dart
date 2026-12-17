import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/auth/reset_password/domain/entities/reset_pass_entity.dart';
import 'package:elzefir/features/auth/reset_password/domain/repo/reset_pass_repo.dart';
import 'package:elzefir/features/auth/reset_password/domain/usecases/reset_pass_usecases.dart';
import 'package:elzefir/features/auth/reset_password/present/bloc/reset_pass_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_inputs/form_inputs.dart';
import 'package:formz/formz.dart';

class _FakeResetPassRepo implements ResetPassRepo {
  ApiResult<void> result = const ApiResult.success(data: null);
  String? lastOldPassword;
  String? lastNewPassword;

  @override
  Future<ApiResult<void>> resetPass({
    required String oldPassword,
    required String newPassword,
  }) async {
    lastOldPassword = oldPassword;
    lastNewPassword = newPassword;
    return result;
  }
}

ResetPassEntity _validEntity() {
  return ResetPassEntity(
    oldPassword: PasswordFormInput.dirty('secret123'),
    newPassword: PasswordFormInput.dirty('secret456'),
    confirmPassword: PasswordFormInput.dirty('secret456'),
  );
}

void main() {
  late _FakeResetPassRepo repo;
  late ResetPassBloc bloc;

  setUp(() {
    repo = _FakeResetPassRepo();
    bloc = ResetPassBloc(ResetPassUseCases(repo));
  });

  tearDown(() => bloc.close());

  test('dataChanged with a valid form marks it as success', () async {
    bloc.add(ResetPassEvent.dataChanged(resetPassEntity: _validEntity()));
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.formzSubmissionStatus, FormzSubmissionStatus.success);
  });

  test('dataChanged with mismatched confirmation marks failure', () async {
    final entity = ResetPassEntity(
      oldPassword: PasswordFormInput.dirty('secret123'),
      newPassword: PasswordFormInput.dirty('secret456'),
      confirmPassword: PasswordFormInput.dirty('different'),
    );

    bloc.add(ResetPassEvent.dataChanged(resetPassEntity: entity));
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.formzSubmissionStatus, FormzSubmissionStatus.failure);
  });

  test('resetPass success sends both passwords and emits success', () async {
    final states = <ResetPassState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    bloc.add(ResetPassEvent.dataChanged(resetPassEntity: _validEntity()));
    await pumpEventQueue();

    bloc.add(const ResetPassEvent.resetPass());
    await pumpEventQueue();

    expect(repo.lastOldPassword, 'secret123');
    expect(repo.lastNewPassword, 'secret456');
    expect(states.whereType<ResetPassSuccess>(), isNotEmpty);
    expect(bloc.state, isA<ResetPassState>());
  });

  test('resetPass failure emits failure then restores loaded', () async {
    repo.result = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );
    final states = <ResetPassState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    bloc.add(ResetPassEvent.dataChanged(resetPassEntity: _validEntity()));
    await pumpEventQueue();

    bloc.add(const ResetPassEvent.resetPass());
    await pumpEventQueue();

    expect(states.whereType<ResetPassFailure>(), isNotEmpty);
    expect(bloc.state.mapOrNull(loaded: (state) => state), isNotNull);
  });
}
