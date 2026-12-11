import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/core/services/pusher_service.dart';
import 'package:elzefir/features/profile/domain/entities/presigned_url_entity.dart';
import 'package:elzefir/features/profile/domain/entities/profile_entity.dart';
import 'package:elzefir/features/profile/domain/entities/update_profile_req_entity.dart';
import 'package:elzefir/features/profile/domain/repo/profile_repo.dart';
import 'package:elzefir/features/profile/domain/use_cases/profile_use_cases.dart';
import 'package:elzefir/features/profile/present/bloc/profile_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_inputs/form_inputs.dart';

class _FakeProfileRepo implements ProfileRepo {
  ApiResult<ProfileEntity> result = ApiResult.success(data: ProfileEntity());

  @override
  Future<ApiResult<ProfileEntity>> getProfile() async => result;

  @override
  Future<ApiResult<PresignedUrlEntity>> presignedAvatarUrl({
    required String extension,
  }) async => const ApiResult.success(data: null);

  @override
  Future<ApiResult<ProfileEntity>> updateProfile({
    required UpdateProfileReqEntity updateProfileReqEntity,
  }) async => const ApiResult.success(data: null);
}

class _FakePusher implements PusherService {
  @override
  Future<void> subscribeUser({required String userId}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<ProfileBloc> _createBloc() async {
  await getIt.reset();
  final repo = _FakeProfileRepo()
    ..result = ApiResult.success(
      data: ProfileEntity(id: 1, name: GenericFormInput.dirty(value: 'أحمد')),
    );
  final bloc = ProfileBloc(ProfileUseCases(repo));
  getIt.registerSingleton<PusherService>(_FakePusher());
  addTearDown(() async {
    await bloc.close();
    await getIt.reset();
  });
  return bloc;
}

void main() {
  test('getProfile يحمّل بيانات الملف', () async {
    final bloc = await _createBloc();

    bloc.add(const ProfileEvent.getProfile());
    await pumpEventQueue();

    expect(
      bloc.state.maybeMap(
        loaded: (s) => s.profile.name?.value,
        orElse: () => null,
      ),
      'أحمد',
    );
  });

  test('dataChanged يحدّث نسخة التحرير بعد التحميل', () async {
    final bloc = await _createBloc();
    bloc.add(const ProfileEvent.getProfile());
    await pumpEventQueue();

    bloc.add(
      ProfileEvent.dataChanged(
        updatedProfile: ProfileEntity(
          name: GenericFormInput.dirty(value: 'أحمد علي'),
        ),
      ),
    );
    await pumpEventQueue();

    expect(
      bloc.state.maybeMap(
        loaded: (s) => s.updatedProfile?.name?.value,
        orElse: () => null,
      ),
      'أحمد علي',
    );
  });
}
