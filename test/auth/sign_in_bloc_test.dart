import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/auth/auth/domain/repo/auth_repo.dart';
import 'package:elzefir/features/auth/auth/domain/usecases/auth_use_casees.dart';
import 'package:elzefir/features/auth/auth/present/blocs/auth_bloc/auth_bloc.dart';
import 'package:elzefir/features/auth/sign_in/data/models/email_res_model.dart';
import 'package:elzefir/features/auth/sign_in/domain/entities/identity_input.dart';
import 'package:elzefir/features/auth/sign_in/domain/entities/sign_in_req_entity.dart';
import 'package:elzefir/features/auth/sign_in/domain/repo/sign_in_repo.dart';
import 'package:elzefir/features/auth/sign_in/domain/use_cases/sign_in_use_cases.dart';
import 'package:elzefir/features/auth/sign_in/present/blocs/bloc/sign_in_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_inputs/form_inputs.dart';

class _FakeAuthRepo implements AuthRepo {
  @override
  Future<ApiResult<void>> checkFirebase() async {
    return const ApiResult.success(data: null);
  }

  @override
  Future<ApiResult<void>> check() async {
    return const ApiResult.success(data: null);
  }

  @override
  Future<ApiResult<void>> authToken() async {
    return const ApiResult.success(data: null);
  }

  @override
  Future<ApiResult<void>> signOut() async {
    return const ApiResult.success(data: null);
  }

  @override
  Future<ApiResult<void>> firebaseSignOut() async {
    return const ApiResult.success(data: null);
  }
}

class _FakeRepo implements SignInRepo {
  ApiResult<void> result = const ApiResult.success(data: null);
  int signInCalls = 0;

  @override
  Future<ApiResult<void>> signIn({required SignInReqEntity signIn}) async {
    signInCalls++;
    return result;
  }

  @override
  Future<ApiResult<EmailResModel>> getEmail({required String username}) {
    throw UnimplementedError();
  }
}

void main() {
  test('dataChanged updates the loaded sign in data', () async {
    final bloc = SignInBloc(signInUseCases: SignInUseCases(_FakeRepo()));
    addTearDown(bloc.close);

    bloc.add(
      SignInEvent.dataChanged(
        signIn: SignInReqEntity.init().copyWith(rememberMe: true),
      ),
    );
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (s) => s);
    expect(loaded, isNotNull);
    expect(loaded!.signIn.rememberMe, isTrue);
  });

  test('signIn success resets the loaded sign in data', () async {
    await getIt.reset();
    final authBloc = AuthBloc(AuthUseCases(authRepo: _FakeAuthRepo()));
    getIt.registerSingleton<AuthBloc>(authBloc);
    addTearDown(() async {
      await authBloc.close();
      await getIt.reset();
    });
    final repo = _FakeRepo();
    final bloc = SignInBloc(signInUseCases: SignInUseCases(repo));
    addTearDown(bloc.close);

    bloc.add(
      SignInEvent.dataChanged(
        signIn: SignInReqEntity.init().copyWith(
          email: IdentityInput.dirty('user@example.com'),
          password: PasswordFormInput.dirty('secret123'),
        ),
      ),
    );
    await pumpEventQueue();

    final states = <SignInState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);

    bloc.add(const SignInEvent.signIn());
    await pumpEventQueue(times: 100);

    expect(repo.signInCalls, 1);
    final lastLoaded = states.last.maybeMap(
      loaded: (loaded) => loaded.signIn.email?.value ?? '',
      orElse: () => 'x',
    );
    expect(lastLoaded, isEmpty);
  });

  test(
    'signIn failure restores the loaded state and keeps the input',
    () async {
      final repo = _FakeRepo()
        ..result = ApiResult.failure(
          errorInfo: const ErrorInfo(message: 'invalid credentials'),
        );
      final bloc = SignInBloc(signInUseCases: SignInUseCases(repo));
      addTearDown(bloc.close);

      bloc.add(
        SignInEvent.dataChanged(
          signIn: SignInReqEntity.init().copyWith(
            email: IdentityInput.dirty('user@example.com'),
            password: PasswordFormInput.dirty('secret123'),
          ),
        ),
      );
      await pumpEventQueue();

      bloc.add(const SignInEvent.signIn());
      await pumpEventQueue();

      expect(repo.signInCalls, 1);
      final loaded = bloc.state.mapOrNull(loaded: (s) => s);
      expect(loaded, isNotNull);
      expect(loaded!.signIn.email?.value, 'user@example.com');
    },
  );
}
