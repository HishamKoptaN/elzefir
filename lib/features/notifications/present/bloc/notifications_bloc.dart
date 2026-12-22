import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:error_handler/error_handler.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/notifications_use_cases.dart';
part 'notifications_bloc.freezed.dart';
part 'notifications_event.dart';
part 'notifications_state.dart';

@singleton
class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsUseCases useCases;

  /// ÙŠÙ…Ù†Ø¹ ÙØªØ­ Ø£ÙƒØ«Ø± Ù…Ù† Ø§Ø´ØªØ±Ø§Ùƒ ÙˆØ§Ø­Ø¯ Ø¹Ù„Ù‰ Ø§Ù„Ø¨Ø« Ù†ÙØ³Ù‡ Ø¹Ù†Ø¯ ØªÙƒØ±Ø§Ø± Ø­Ø¯Ø« `watch`.
  bool _watching = false;

  NotificationsBloc(this.useCases) : super(NotificationsState.initial()) {
    on<NotificationsEvent>((event, emit) async {
      await event.when(
        watch: () async {
          if (_watching) {
            return;
          }
          _watching = true;
          try {
            await useCases.getNotifications();
          } catch (e) {
            emit(
              NotificationsState.failure(
                apiErrorModel: ErrorInfo(message: e.toString()),
              ),
            );
          }
          await emit.forEach<List<NotificationEntity>>(
            useCases.watch(),
            onData: (notifications) {
              return NotificationsState.loaded(
                notifications: notifications,
                unreadCount: notifications.where((n) {
                  return !n.read;
                }).length,
              );
            },
            onError: (error, stackTrace) {
              return NotificationsState.failure(
                apiErrorModel: ErrorInfo(message: error.toString()),
              );
            },
          );
          _watching = false;
        },
        markAsRead: (id) async {
          await useCases.markAsRead(id: id);
        },
      );
    },
        // ÙŠÙ†ØªÙ‡ÙŠ Ø¥Ø¹Ø¯Ø§Ø¯ Ø§Ù„Ø§Ø´ØªØ±Ø§Ùƒ Ø³Ø±ÙŠØ¹Ø§Ù‹ØŒ ÙØªÙØ¹Ø§Ù„Ø¬ Ø¨Ø§Ù‚ÙŠ Ø§Ù„Ø£Ø­Ø¯Ø§Ø« Ø¨Ø´ÙƒÙ„ Ù…ØªØ²Ø§Ù…Ù†.
        transformer: concurrent());
  }
}
