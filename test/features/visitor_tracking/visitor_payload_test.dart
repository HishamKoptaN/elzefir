import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:elzefir/features/visitor_tracking/data/visitor_data_src.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final timestamp = FieldValue.serverTimestamp();

  test('stats/visitors payload uses only keys allowed by Firestore rules', () {
    const allowedKeys = {
      'totalVisits',
      'uniqueVisitors',
      'lastVisitAt',
      'daily',
    };

    final firstVisit = buildVisitorStatsUpdate(
      timestamp: timestamp,
      isFirstVisit: true,
      dayKey: '2026-12-08',
    );
    final returningVisit = buildVisitorStatsUpdate(
      timestamp: timestamp,
      isFirstVisit: false,
      dayKey: '2026-12-08',
    );

    expect(firstVisit.keys.toSet().difference(allowedKeys), isEmpty);
    expect(firstVisit.keys.toSet(), containsAll(allowedKeys));
    expect(returningVisit.keys, isNot(contains('uniqueVisitors')));
    expect(
      returningVisit.keys,
      containsAll(allowedKeys.difference({'uniqueVisitors'})),
    );
    expect((firstVisit['daily']! as Map).keys.single, '2026-12-08');
  });

  test('visitors payload uses only keys allowed by Firestore rules', () {
    const allowedKeys = {'firstSeenAt', 'lastSeenAt', 'visits'};

    final firstVisit = buildVisitorUpdate(
      timestamp: timestamp,
      isFirstVisit: true,
    );
    final returningVisit = buildVisitorUpdate(
      timestamp: timestamp,
      isFirstVisit: false,
    );

    expect(firstVisit.keys.toSet(), allowedKeys);
    expect(
      returningVisit.keys.toSet(),
      allowedKeys.difference({'firstSeenAt'}),
    );
  });
}
