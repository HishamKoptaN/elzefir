import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:error_handler/error_handler.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/auth/auth/domain/repo/auth_repo.dart';
import 'package:elzefir/features/auth/auth/domain/usecases/auth_use_casees.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepo implements AuthRepo {
  ApiResult<void> checkFirebaseResult = const ApiResult.success(data: null);
  ApiResult<void> checkResult = const ApiResult.success(data: null);
  ApiResult<void> authTokenResult = const ApiResult.success(data: null);
  ApiResult<void> firebaseSignOutResult = const ApiResult.success(data: null);
  int signOutCalls = 0;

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
    signOutCalls++;
    return const ApiResult.success(data: null);
  }

  @override
  Future<ApiResult<void>> firebaseSignOut() async {
    return firebaseSignOutResult;
  }
}

bool _isFailure(ApiResult<void> result) {
  return result.when(success: (_) => false, failure: (_) => true);
}

void main() {
  late _FakeAuthRepo repo;
  late AuthUseCases useCases;

  setUp(() async {
    await getIt.reset();
    repo = _FakeAuthRepo();
    useCases = AuthUseCases(authRepo: repo);
    getIt.registerSingleton<AuthUseCases>(useCases);
  });

  tearDown(() async {
    await getIt.reset();
  });

  test('check ÙŠÙ…Ø±Ø± Ù†ØªÙŠØ¬Ø© ÙØ­Øµ Ø§Ù„Ù…Ø³ØªØ®Ø¯Ù… Ø¨Ø¹Ø¯ Ù†Ø¬Ø§Ø­ ÙØ­Øµ ÙØ§ÙŠØ±Ø¨ÙŠØ²', () async {
    repo.checkResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'no user'),
    );

    final result = await useCases.check();

    expect(_isFailure(result), isTrue);
  });

  test('check ÙŠØ±Ø¬Ø¹ Ø±Ù…Ø² Ø§Ù„Ø¬Ù„Ø³Ø© Ø¹Ù†Ø¯ ÙØ´Ù„ ÙØ­Øµ ÙØ§ÙŠØ±Ø¨ÙŠØ²', () async {
    repo.checkFirebaseResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );

    final result = await useCases.check();

    expect(_isFailure(result), isFalse);
  });

  test('signOut ÙŠÙ†ÙØ° Ø®Ø±ÙˆØ¬ Ø§Ù„Ù€ API Ø«Ù… ÙØ§ÙŠØ±Ø¨ÙŠØ² ÙˆÙŠØ±Ø¬Ø¹ Ù†ØªÙŠØ¬ØªÙ‡', () async {
    repo.firebaseSignOutResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'offline'),
    );

    final result = await useCases.signOut();

    expect(repo.signOutCalls, 1);
    expect(_isFailure(result), isTrue);
  });
}
