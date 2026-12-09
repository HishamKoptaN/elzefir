import 'package:elzefir/features/home/domain/entities/working_hours_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('fromFirestore', () {
    test('يعيد الافتراضي عند غياب البيانات', () {
      final hours = WorkingHoursEntity.fromFirestore(const {});

      expect(hours.openMinutes, 540);
      expect(hours.closeMinutes, 1380);
      expect(hours.days, [1, 2, 3, 4, 5, 6, 7]);
      expect(hours.isOpenOverride, isNull);
    });

    test('يفهم الساعات والأرقام والنصوص العربية', () {
      final hours = WorkingHoursEntity.fromFirestore({
        'open': 9,
        'closeTime': '9:30 مساء',
        'days': ['1', 3, 9],
        'status': 'مفتوح',
      });

      expect(hours.openMinutes, 540);
      expect(hours.closeMinutes, 1290);
      expect(hours.days, [1, 3]);
      expect(hours.isOpenOverride, isTrue);
    });

    test('يفهم isOpen المغلقة', () {
      expect(
        WorkingHoursEntity.fromFirestore({'isOpen': false}).isOpenOverride,
        isFalse,
      );
      expect(
        WorkingHoursEntity.fromFirestore({'status': 'closed'}).isOpenOverride,
        isFalse,
      );
    });
  });

  group('isOpenNow', () {
    test('يحترم الحالة اليدوية', () {
      const open = WorkingHoursEntity(
        openMinutes: 0,
        closeMinutes: 0,
        days: [],
        isOpenOverride: true,
      );
      const closed = WorkingHoursEntity(
        openMinutes: 0,
        closeMinutes: 1439,
        days: [1, 2, 3, 4, 5, 6, 7],
        isOpenOverride: false,
      );

      expect(open.isOpenNow, isTrue);
      expect(closed.isOpenNow, isFalse);
    });

    test('يحسب تلقائياً من الأيام والمواعيد', () {
      const allDay = WorkingHoursEntity(
        openMinutes: 0,
        closeMinutes: 1439,
        days: [1, 2, 3, 4, 5, 6, 7],
      );
      const noDays = WorkingHoursEntity(
        openMinutes: 0,
        closeMinutes: 1439,
        days: [],
      );

      expect(allDay.isOpenNow, isTrue);
      expect(noDays.isOpenNow, isFalse);
    });
  });

  group('التنسيق', () {
    test('formattedTime بصيغة 12 ساعة', () {
      const hours = WorkingHoursEntity(
        openMinutes: 540,
        closeMinutes: 1380,
        days: [],
      );

      expect(hours.formattedTime, 'من 9:00 صباحاً حتى 11:00 مساءً');
      expect(hours.formattedTimeShort, '9:00 ص - 11:00 م');
    });

    test('formattedDays يدمج الأيام المتتالية', () {
      expect(
        const WorkingHoursEntity(
          openMinutes: 0,
          closeMinutes: 0,
          days: [1, 2, 3, 4, 5, 6, 7],
        ).formattedDays,
        'يومياً',
      );
      expect(
        const WorkingHoursEntity(
          openMinutes: 0,
          closeMinutes: 0,
          days: [6, 7, 1],
        ).formattedDays,
        'من السبت إلى الاثنين',
      );
      expect(
        const WorkingHoursEntity(
          openMinutes: 0,
          closeMinutes: 0,
          days: [3],
        ).formattedDays,
        'الأربعاء',
      );
    });
  });
}
