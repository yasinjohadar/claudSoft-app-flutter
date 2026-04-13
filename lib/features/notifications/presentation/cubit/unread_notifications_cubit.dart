import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';

/// عدد الإشعارات غير المقروءة لشارة التطبيق (GET /notifications/unread-count).
class UnreadNotificationsCubit extends Cubit<int> {
  UnreadNotificationsCubit(this._repository) : super(0);

  final NotificationsRepository _repository;

  Future<void> refresh() async {
    final result = await _repository.getUnreadCount();
    result.when(
      success: emit,
      error: (_) => emit(0),
    );
  }
}
