import 'dart:async';

import 'package:elzefir/core/errors/models/error_info.dart';
import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/core/update/domain/entities/version_info_entity.dart';
import 'package:elzefir/core/update/domain/repo/update_repo.dart';
import 'package:elzefir/core/update/domain/use_cases/update_use_cases.dart';
import 'package:elzefir/core/update/present/bloc/update_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeUpdateRepo implements UpdateRepo {
  ApiResult<VersionInfoEntity> result = const ApiResult.success(
    data: VersionInfoEntity(buildNumber: '10'),
  );

  @override
  Future<ApiResult<VersionInfoEntity>> check() async {
    return result;
  }
}

UpdateBloc _buildBloc(_FakeUpdateRepo repo) {
  return UpdateBloc(updateUseCases: UpdateUseCases(updateRepo: repo));
}

void main() {
  test('check success emits an available update and completes', () async {
    final bloc = _buildBloc(_FakeUpdateRepo());
    addTearDown(bloc.close);
    final completer = Completer<void>();

    bloc.add(UpdateEvent.check(onComplete: completer));
    await pumpEventQueue();

    expect(completer.isCompleted, isTrue);
    expect(bloc.state.mapOrNull(appUpdateAvailable: (state) => state), isNotNull);
  });

  test('check failure emits failure and completes', () async {
    final repo = _FakeUpdateRepo()
      ..result = ApiResult.failure(errorInfo: const ErrorInfo(message: 'boom'));
    final bloc = _buildBloc(repo);
    addTearDown(bloc.close);
    final completer = Completer<void>();

    bloc.add(UpdateEvent.check(onComplete: completer));
    await pumpEventQueue();

    expect(completer.isCompleted, isTrue);
    expect(bloc.state.mapOrNull(failure: (state) => state), isNotNull);
  });
}
