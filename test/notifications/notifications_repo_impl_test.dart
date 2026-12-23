import 'package:elzefir/core/networking/api_result.dart';
import 'package:elzefir/features/notifications/data/repo_impl/notifications_repo_impl.dart';
import 'package:elzefir/features/notifications/domain/entities/notification_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromString يطابق كل الأنواع المعروفة', () {
    for (final type in NotificationType.values) {
      expect(NotificationType.fromString(type: type.name), type);
    }
  });

  test('NotificationEntity له قيم افتراضية آمنة', () {
    const notification = NotificationEntity(id: '1');

    expect(notification.title, '');
    expect(notification.read, isFalse);
    expect(notification.type, NotificationType.info);
    expect(notification.data, isEmpty);
  });

  test('fromString يطابق النوع المعروف ويرجع info لغير المعروف', () {
    expect(
      NotificationType.fromString(type: 'new_order'),
      NotificationType.newOrder,
    );
    expect(
      NotificationType.fromString(type: 'unknown'),
      NotificationType.info,
    );
  });

  test('يحفظ الإشعار في البث ويعلّمه مقروءًا', () async {
    final repo = NotificationsRepoImpl();
    await repo.saveNotification(
      notification: const NotificationEntity(id: '1', title: 'طلبك جاهز'),
    );

    final first = await repo.watch().first;
    expect(first.single.title, 'طلبك جاهز');
    expect(first.single.read, isFalse);

    final result = await repo.getNotifications();
    expect(
      result.when(success: (_) => true, failure: (_) => false),
      isTrue,
    );

    await repo.markAsRead(id: '1');
    final after = await repo.watch().first;
    expect(after.single.read, isTrue);
  });
}
