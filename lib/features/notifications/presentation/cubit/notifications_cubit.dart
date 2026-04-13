import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/notifications/presentation/cubit/notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._repository) : super(NotificationsInitial());

  final NotificationsRepository _repository;

  Future<void> loadNotifications() async {
    emit(NotificationsLoading());

    final result = await _repository.getNotifications(limit: 100);
    result.when(
      success: (list) {
        final unread = list.where((n) => !n.isRead).toList();
        final read = list.where((n) => n.isRead).toList();
        emit(NotificationsLoaded(
          allNotifications: list,
          unreadNotifications: unread,
          readNotifications: read,
          unreadCount: unread.length,
        ));
      },
      error: (msg) => emit(NotificationsError(msg)),
    );
  }

  Future<void> markAsRead(String notificationId) async {
    final res = await _repository.markAsRead(notificationId);
    if (!res.isSuccess) {
      return;
    }

    final currentState = state;
    if (currentState is NotificationsLoaded) {
      final updatedAll = currentState.allNotifications.map((n) {
        if (n.id == notificationId) {
          return n.copyWith(isRead: true);
        }
        return n;
      }).toList();

      final updatedUnread = updatedAll.where((n) => !n.isRead).toList();
      final updatedRead = updatedAll.where((n) => n.isRead).toList();

      emit(NotificationsLoaded(
        allNotifications: updatedAll,
        unreadNotifications: updatedUnread,
        readNotifications: updatedRead,
        unreadCount: updatedUnread.length,
      ));
    }
  }

  Future<void> markAllAsRead() async {
    final res = await _repository.markAllAsRead();
    if (!res.isSuccess) {
      return;
    }

    final currentState = state;
    if (currentState is NotificationsLoaded) {
      final updatedAll =
          currentState.allNotifications.map((n) => n.copyWith(isRead: true)).toList();

      emit(NotificationsLoaded(
        allNotifications: updatedAll,
        unreadNotifications: const [],
        readNotifications: updatedAll,
        unreadCount: 0,
      ));
    }
  }

  Future<int> getUnreadCountFromApi() async {
    final r = await _repository.getUnreadCount();
    return r.when(success: (c) => c, error: (_) => 0);
  }
}
