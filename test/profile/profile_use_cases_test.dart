import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/profile/domain/entities/presigned_url_entity.dart';
import 'package:elzefir/features/profile/domain/entities/profile_entity.dart';
import 'package:elzefir/features/profile/domain/entities/update_profile_req_entity.dart';
import 'package:elzefir/features/profile/domain/repo/profile_repo.dart';
import 'package:elzefir/features/profile/domain/use_cases/profile_use_cases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_io/io.dart';

class _FakeProfileRepo implements ProfileRepo {
  ApiResult<ProfileEntity> profileResult = ApiResult.success(
    data: ProfileEntity(),
  );
  ApiResult<PresignedUrlEntity> presignedResult = ApiResult.success(
    data: PresignedUrlEntity(filePath: 'avatars/a.png'),
  );
  ApiResult<ProfileEntity> updateResult = const ApiResult.success(data: null);
  bool throwOnUpdate = false;
  UpdateProfileReqEntity? lastUpdate;
  int presignedCalls = 0;

  @override
  Future<ApiResult<ProfileEntity>> getProfile() async {
    return profileResult;
  }

  @override
  Future<ApiResult<PresignedUrlEntity>> presignedAvatarUrl({
    required String extension,
  }) async {
    presignedCalls++;
    return presignedResult;
  }

  @override
  Future<ApiResult<ProfileEntity>> updateProfile({
    required UpdateProfileReqEntity updateProfileReqEntity,
  }) async {
    if (throwOnUpdate) throw Exception('upload failed');
    lastUpdate = updateProfileReqEntity;
    return updateResult;
  }
}

void main() {
  late _FakeProfileRepo repo;
  late ProfileUseCases useCases;

  setUp(() {
    repo = _FakeProfileRepo();
    useCases = ProfileUseCases(repo);
  });

  test('getProfile يمرر نتيجة المستودع', () async {
    repo.profileResult = ApiResult.success(data: ProfileEntity(id: 1));

    final result = await useCases.getProfile();

    expect(
      result.when(success: (profile) => profile?.id, failure: (_) => null),
      1,
    );
  });

  test('updateProfile بلا صورة لا يطلب رابط رفع', () async {
    await useCases.updateProfile(
      updateProfileReqEntity: UpdateProfileReqEntity(name: 'أحمد'),
    );

    expect(repo.presignedCalls, 0);
    expect(repo.lastUpdate?.name, 'أحمد');
  });

  test('updateProfile بصورة يضيف مسار الرفع بعد الحصول على الرابط', () async {
    await useCases.updateProfile(
      updateProfileReqEntity: UpdateProfileReqEntity(
        avatar: File('photo.png'),
      ),
    );

    expect(repo.presignedCalls, 1);
    expect(repo.lastUpdate?.avatarPath, 'avatars/a.png');
  });

  test('updateProfile يفشل إذا فشل رابط الرفع', () async {
    repo.presignedResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'no presign'),
    );

    final result = await useCases.updateProfile(
      updateProfileReqEntity: UpdateProfileReqEntity(
        avatar: File('photo.png'),
      ),
    );

    expect(result.when(success: (_) => false, failure: (_) => true), isTrue);
    expect(repo.lastUpdate, isNull);
  });

  test('updateProfile يرجع رسالة واضحة إذا فشل الرفع', () async {
    repo.throwOnUpdate = true;

    final result = await useCases.updateProfile(
      updateProfileReqEntity: UpdateProfileReqEntity(
        avatar: File('photo.png'),
      ),
    );

    final message = result.when(success: (_) => '', failure: (e) => e.message);
    expect(message, 'Failed to upload avatar');
  });
}
