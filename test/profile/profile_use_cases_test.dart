import 'package:error_handler/error_handler.dart';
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

  test('getProfile ÙŠÙ…Ø±Ø± Ù†ØªÙŠØ¬Ø© Ø§Ù„Ù…Ø³ØªÙˆØ¯Ø¹', () async {
    repo.profileResult = ApiResult.success(data: ProfileEntity(id: 1));

    final result = await useCases.getProfile();

    expect(
      result.when(success: (profile) => profile?.id, failure: (_) => null),
      1,
    );
  });

  test('updateProfile Ø¨Ù„Ø§ ØµÙˆØ±Ø© Ù„Ø§ ÙŠØ·Ù„Ø¨ Ø±Ø§Ø¨Ø· Ø±ÙØ¹', () async {
    await useCases.updateProfile(
      updateProfileReqEntity: UpdateProfileReqEntity(name: 'Ø£Ø­Ù…Ø¯'),
    );

    expect(repo.presignedCalls, 0);
    expect(repo.lastUpdate?.name, 'Ø£Ø­Ù…Ø¯');
  });

  test('updateProfile Ø¨ØµÙˆØ±Ø© ÙŠØ¶ÙŠÙ Ù…Ø³Ø§Ø± Ø§Ù„Ø±ÙØ¹ Ø¨Ø¹Ø¯ Ø§Ù„Ø­ØµÙˆÙ„ Ø¹Ù„Ù‰ Ø§Ù„Ø±Ø§Ø¨Ø·', () async {
    await useCases.updateProfile(
      updateProfileReqEntity: UpdateProfileReqEntity(
        avatar: File('photo.png'),
      ),
    );

    expect(repo.presignedCalls, 1);
    expect(repo.lastUpdate?.avatarPath, 'avatars/a.png');
  });

  test('updateProfile ÙŠÙØ´Ù„ Ø¥Ø°Ø§ ÙØ´Ù„ Ø±Ø§Ø¨Ø· Ø§Ù„Ø±ÙØ¹', () async {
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

  test('updateProfile ÙŠØ±Ø¬Ø¹ Ø±Ø³Ø§Ù„Ø© ÙˆØ§Ø¶Ø­Ø© Ø¥Ø°Ø§ ÙØ´Ù„ Ø§Ù„Ø±ÙØ¹', () async {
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
