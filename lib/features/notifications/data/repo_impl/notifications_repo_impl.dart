import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../../core/networking/api_result.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repo/notifications_repo.dart';

/// مستودع الإشعارات المحلي: يعتمد على Firebase فقط، بلا أي API خارجي.
///
/// تُغذي القائمة من دفع الإشعارات أو أي مصدر محلي عبر [saveNotification]،
/// و[getNotifications] لا يجري أي طلب شبكي.
@Singleton(as: NotificationsRepo)
class NotificationsRepoImpl implements NotificationsRepo {
  final _nots$ = BehaviorSubject<List<NotificationEntity>>.seeded([]);

  @override
  Stream<List<NotificationEntity>> watch() {
    return _nots$.stream;
  }

  @override
  Future<void> saveNotification({
    required NotificationEntity notification,
  }) async {
    _nots$.add([..._nots$.value, notification]);
  }

  @override
  Future<ApiResult<void>> getNotifications() async {
    return const ApiResult.success(data: null);
  }

  @override
  Future<ApiResult<void>> markAsRead({required String id}) async {
    final updated = _nots$.value.map((notification) {
      if (notification.id == id) {
        return notification.copyWith(read: true);
      }
      return notification;
    }).toList();
    _nots$.add(updated);
    return const ApiResult.success(data: null);
  }
}
