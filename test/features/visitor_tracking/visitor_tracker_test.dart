import 'package:elzefir/core/globals/database/shared_pref_keys.dart';
import 'package:elzefir/features/visitor_tracking/domain/visitor_repository.dart';
import 'package:elzefir/features/visitor_tracking/domain/visitor_tracker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Visit = ({String visitorId, bool isFirstVisit, int visitNumber});

class _RecordingRepo implements VisitorRepository {
  final List<_Visit> visits = [];

  @override
  Future<void> recordVisit({
    required String visitorId,
    required bool isFirstVisit,
    int visitNumber = 1,
  }) async {
    visits.add((
      visitorId: visitorId,
      isFirstVisit: isFirstVisit,
      visitNumber: visitNumber,
    ));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('الزيارة الأولى تولّد معرفًا وتُسجّل رقم 1', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = _RecordingRepo();

    await VisitorTracker(repo).track();

    expect(repo.visits.single.isFirstVisit, isTrue);
    expect(repo.visits.single.visitNumber, 1);
    expect(repo.visits.single.visitorId, startsWith('v-'));
  });

  test('الزيارة الثانية تعيد المعرف نفسه وترفع الرقم', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = _RecordingRepo();
    final tracker = VisitorTracker(repo);

    await tracker.track();
    await tracker.track();

    expect(repo.visits[1].visitorId, repo.visits[0].visitorId);
    expect(repo.visits[1].isFirstVisit, isFalse);
    expect(repo.visits[1].visitNumber, 2);
  });

  test('يعيد استخدام المعرف والعداد المحفوظين مسبقًا', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefKeys.visitorId: 'v-saved',
      SharedPrefKeys.visitorVisitCount: 6,
    });
    final repo = _RecordingRepo();

    await VisitorTracker(repo).track();

    expect(repo.visits.single.visitorId, 'v-saved');
    expect(repo.visits.single.visitNumber, 7);
    expect(repo.visits.single.isFirstVisit, isFalse);
  });
}
