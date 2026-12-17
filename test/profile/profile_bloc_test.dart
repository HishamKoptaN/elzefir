import 'package:elzefir/core/di/dependency_injection.dart';
import 'package:elzefir/core/errors/models/error_info.dart';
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
  ApiResult<ProfileEntity> profileResult = ApiResult.success(
    data: ProfileEntity(),
  );
  ApiResult<ProfileEntity> updateResult = const ApiResult.success(data: null);
  UpdateProfileReqEntity? lastUpdate;

  @override
  Future<ApiResult<ProfileEntity>> getProfile() async {
    return profileResult;
  }

  @override
  Future<ApiResult<PresignedUrlEntity>> presignedAvatarUrl({
    required String extension,
  }) async {
    return const ApiResult.success(data: null);
  }

  @override
  Future<ApiResult<ProfileEntity>> updateProfile({
    required UpdateProfileReqEntity updateProfileReqEntity,
  }) async {
    lastUpdate = updateProfileReqEntity;
    return updateResult;
  }
}

class _FakePusher implements PusherService {
  @override
  Future<void> subscribeUser({required String userId}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

Future<(ProfileBloc, _FakeProfileRepo)> _createBloc() async {
  await getIt.reset();
  final repo = _FakeProfileRepo()
    ..profileResult = ApiResult.success(
      data: ProfileEntity(id: 1, name: GenericFormInput.dirty(value: 'أحمد')),
    );
  final bloc = ProfileBloc(ProfileUseCases(repo));
  getIt.registerSingleton<PusherService>(_FakePusher());
  addTearDown(() async {
    await bloc.close();
    await getIt.reset();
  });
  return (bloc, repo);
}

bool _isFailure(ProfileState state) {
  return state.maybeMap(failure: (_) => true, orElse: () => false);
}

void main() {
  test('getProfile يحمّل بيانات الملف', () async {
    final (bloc, _) = await _createBloc();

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

  test('getProfile failure يعرض حالة الفشل', () async {
    final (bloc, repo) = await _createBloc();
    repo.profileResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );

    bloc.add(const ProfileEvent.getProfile());
    await pumpEventQueue();

    expect(_isFailure(bloc.state), isTrue);
  });

  test('dataChanged يحدّث نسخة التحرير بعد التحميل', () async {
    final (bloc, _) = await _createBloc();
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

  test('updateProfile success يرسل البيانات ويصفّر نسخة التحرير', () async {
    final (bloc, repo) = await _createBloc();
    repo.updateResult = ApiResult.success(
      data: ProfileEntity(id: 1, name: GenericFormInput.dirty(value: 'محمد')),
    );
    bloc.add(const ProfileEvent.getProfile());
    await pumpEventQueue();
    bloc.add(
      ProfileEvent.dataChanged(
        updatedProfile: ProfileEntity(
          name: GenericFormInput.dirty(value: 'محمد'),
        ),
      ),
    );
    await pumpEventQueue();
    final states = <ProfileState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);

    bloc.add(const ProfileEvent.updateProfile());
    await pumpEventQueue();

    expect(repo.lastUpdate?.name, 'محمد');
    expect(
      states.any((s) => s.maybeMap(success: (_) => true, orElse: () => false)),
      isTrue,
    );
    final loaded = bloc.state.mapOrNull(loaded: (s) => s);
    expect(loaded?.updatedProfile, isNull);
    expect(loaded?.profile.name?.value, 'محمد');
  });

  test('updateProfile failure يبلّغ ويعيد الحالة المحمّلة', () async {
    final (bloc, repo) = await _createBloc();
    repo.updateResult = ApiResult.failure(
      errorInfo: const ErrorInfo(message: 'boom'),
    );
    bloc.add(const ProfileEvent.getProfile());
    await pumpEventQueue();
    final states = <ProfileState>[];
    final sub = bloc.stream.listen(states.add);
    addTearDown(sub.cancel);

    bloc.add(const ProfileEvent.updateProfile());
    await pumpEventQueue();

    expect(states.any(_isFailure), isTrue);
    expect(bloc.state.mapOrNull(loaded: (s) => s), isNotNull);
  });
}
