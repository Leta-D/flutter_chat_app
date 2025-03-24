import 'package:instaflutter/core/model/notification_model.dart';

abstract class NotificationsRepository {
  Stream<List<NotificationModel>> listenToNotifications(
      {required String userID});

  Future<List<NotificationModel>> fetchNotifications({
    required String userID,
    required int page,
    required int size,
  });

  Future cleanNotificationsStreams();

  updateNotification({required String notificationID, required String userID});
}
