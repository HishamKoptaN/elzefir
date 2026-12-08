import 'package:elzefir/core/analytics/analytics_events.dart';
import 'package:elzefir/core/analytics/analytics_service.dart';
import 'package:elzefir/features/visitor_tracking/data/visitor_data_src.dart';
import 'package:elzefir/features/visitor_tracking/data/visitor_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingVisitorDataSrc extends Fake implements VisitorDataSrc {
  _RecordingVisitorDataSrc(this.calls);

  final List<String> calls;
  String? visitorId;
  bool? isFirstVisit;

  @override
  Future<void> recordVisit({
    required String visitorId,
    required bool isFirstVisit,
  }) async {
    calls.add('data');
    this.visitorId = visitorId;
    this.isFirstVisit = isFirstVisit;
  }
}

class _RecordingAnalyticsService implements AnalyticsService {
  _RecordingAnalyticsService(this.calls);

  final List<String> calls;
  String? eventName;
  Map<String, Object>? parameters;

  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    calls.add('analytics');
    eventName = name;
    this.parameters = parameters;
  }

  @override
  Future<void> logScreenView({required String screenName}) async {}
}

void main() {
  test('زيارة أولى: تمرير المعطيات وتسجيل first_visit', () async {
    final calls = <String>[];
    final dataSrc = _RecordingVisitorDataSrc(calls);
    final analytics = _RecordingAnalyticsService(calls);
    final repo = VisitorRepositoryImpl(dataSrc, analytics);

    await repo.recordVisit(
      visitorId: 'visitor-1',
      isFirstVisit: true,
      visitNumber: 1,
    );

    expect(dataSrc.visitorId, 'visitor-1');
    expect(dataSrc.isFirstVisit, isTrue);
    expect(analytics.eventName, AnalyticsEvents.firstVisit);
    expect(analytics.parameters, {'visit_number': 1});
    expect(calls, ['data', 'analytics']);
  });

  test('زيارة عائدة: returning_visit + visit_number', () async {
    final calls = <String>[];
    final dataSrc = _RecordingVisitorDataSrc(calls);
    final analytics = _RecordingAnalyticsService(calls);
    final repo = VisitorRepositoryImpl(dataSrc, analytics);

    await repo.recordVisit(
      visitorId: 'visitor-2',
      isFirstVisit: false,
      visitNumber: 4,
    );

    expect(dataSrc.visitorId, 'visitor-2');
    expect(dataSrc.isFirstVisit, isFalse);
    expect(analytics.eventName, AnalyticsEvents.returningVisit);
    expect(analytics.parameters, {'visit_number': 4});
    expect(calls, ['data', 'analytics']);
  });
}
