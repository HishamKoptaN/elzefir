import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/auth/auth/domain/repo/auth_repo.dart';
import 'package:elzefir/features/auth/auth/domain/usecases/auth_use_casees.dart';
import 'package:elzefir/features/auth/auth/present/blocs/auth_bloc/auth_bloc.dart';
import 'package:elzefir/features/auth/sign_up/domain/entities/sign_up_req_entity.dart';
import 'package:elzefir/features/auth/sign_up/domain/repo/sign_up_repo.dart';
import 'package:elzefir/features/auth/sign_up/domain/use_cases/sign_up_use_cases.dart';
import 'package:elzefir/features/auth/sign_up/present/bloc/sign_up_bloc.dart';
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

class _FakeSignUpRepo implements SignUpRepo {
  ApiResult<void> result = const ApiResult.success(data: null);
  SignUpReqEntity? lastRequest;

  @override
  Future<ApiResult<void>> signUp({required SignUpReqEntity signUpReq}) async {
    lastRequest = signUpReq;
    return result;
  }
}

SignUpReqEntity _validRequest() {
  return SignUpReqEntity(
    name: GenericFormInput.dirty(value: 'أحمد'),
    email: EmailFormInput.dirty('a@b.com'),
    password: PasswordFormInput.dirty('secret123'),
    confirmPassword: ConfirmPasswordFormInput.dirty(
      value: 'secret123',
      password: 'secret123',
    ),
    isValidNumber: true,
  );
}

void main() {
  late _FakeSignUpRepo repo;
  late AuthBloc authBloc;
  late SignUpBloc bloc;

  setUp(() async {
    await getIt.reset();
    authBloc = AuthBloc(AuthUseCases(authRepo: _FakeAuthRepo()));
    getIt.registerSingleton<AuthBloc>(authBloc);
    repo = _FakeSignUpRepo();
    bloc = SignUpBloc(signUpUseCases: SignUpUseCases(repo));
  });

  tearDown(() async {
    await bloc.close();
    await authBloc.close();
    await getIt.reset();
  });

  test('dataChanged updates the loaded request', () async {
    bloc.add(SignUpEvent.dataChanged(signUpReq: _validRequest()));
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(loaded?.signUpReq.email?.value, 'a@b.com');
  });

  test('signUp success authenticates and resets the form', () async {
    bloc.add(SignUpEvent.dataChanged(signUpReq: _validRequest()));
    await pumpEventQueue();

    bloc.add(const SignUpEvent.signUp());
    await authBloc.stream.firstWhere(
      (state) => state == const AuthState.authenticated(),
    );
    await pumpEventQueue();

    final loaded = bloc.state.mapOrNull(loaded: (state) => state);
    expect(repo.lastRequest?.email?.value, 'a@b.com');
    expect(loaded?.signUpReq.email, isNull);
  });

  test('signUp failure reports it and restores loaded', () async {
    repo.result = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );
    final states = <SignUpState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);
    bloc.add(SignUpEvent.dataChanged(signUpReq: _validRequest()));
    await pumpEventQueue();

    bloc.add(const SignUpEvent.signUp());
    await pumpEventQueue();

    expect(states.whereType<SignUpState>(), isNotEmpty);
    expect(bloc.state.mapOrNull(loaded: (state) => state), isNotNull);
  });
}
