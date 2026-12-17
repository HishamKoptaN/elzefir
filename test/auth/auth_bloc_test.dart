import 'dart:async';

import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/auth/auth/domain/repo/auth_repo.dart';
import 'package:elzefir/features/auth/auth/domain/usecases/auth_use_casees.dart';
import 'package:elzefir/features/auth/auth/present/blocs/auth_bloc/auth_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepo implements AuthRepo {
  ApiResult<void> checkFirebaseResult = const ApiResult.success(data: null);
  ApiResult<void> checkResult = const ApiResult.success(data: null);
  ApiResult<void> authTokenResult = const ApiResult.success(data: null);
  ApiResult<void> signOutResult = const ApiResult.success(data: null);
  ApiResult<void> firebaseSignOutResult = const ApiResult.success(data: null);

  @override
  Future<ApiResult<void>> checkFirebase() async {
    return checkFirebaseResult;
  }

  @override
  Future<ApiResult<void>> check() async {
    return checkResult;
  }

  @override
  Future<ApiResult<void>> authToken() async {
    return authTokenResult;
  }

  @override
  Future<ApiResult<void>> signOut() async {
    return signOutResult;
  }

  @override
  Future<ApiResult<void>> firebaseSignOut() async {
    return firebaseSignOutResult;
  }
}

void main() {
  late _FakeAuthRepo repo;
  late AuthBloc bloc;

  setUp(() async {
    await getIt.reset();
    repo = _FakeAuthRepo();
    final useCases = AuthUseCases(authRepo: repo);
    getIt.registerSingleton<AuthUseCases>(useCases);
    bloc = AuthBloc(useCases);
  });

  tearDown(() async {
    await bloc.close();
    await getIt.reset();
  });

  test('check success marks the user as authenticated', () async {
    final completer = Completer<void>();

    bloc.add(AuthEvent.check(onComplete: completer));
    await pumpEventQueue();

    expect(completer.isCompleted, isTrue);
    expect(bloc.state, const AuthState.authenticated());
  });

  test('check falls back to the token when firebase check fails', () async {
    repo.checkFirebaseResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );
    final completer = Completer<void>();

    bloc.add(AuthEvent.check(onComplete: completer));
    await completer.future;

    expect(bloc.state, const AuthState.authenticated());
  });

  test('authToken failure marks the user as unauthenticated', () async {
    repo.authTokenResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );

    bloc.add(const AuthEvent.authToken());
    await pumpEventQueue();

    expect(bloc.state, const AuthState.unauthenticated());
  });

  test('emitAuthenticated emits the authenticated state', () async {
    bloc.add(const AuthEvent.emitAuthenticated());
    await pumpEventQueue();

    expect(bloc.state, const AuthState.authenticated());
  });

  test('signedOut success ends unauthenticated', () async {
    bloc.add(const AuthEvent.signedOut());
    await pumpEventQueue();

    expect(bloc.state, const AuthState.unauthenticated());
  });

  test('signedOut failure reports it then ends unauthenticated', () async {
    repo.firebaseSignOutResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );
    final states = <AuthState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);

    bloc.add(const AuthEvent.signedOut());
    await pumpEventQueue();

    final hasFailure = states.any(
      (state) => state.maybeMap(failure: (_) => true, orElse: () => false),
    );
    expect(hasFailure, isTrue);
    expect(bloc.state, const AuthState.unauthenticated());
  });
}
