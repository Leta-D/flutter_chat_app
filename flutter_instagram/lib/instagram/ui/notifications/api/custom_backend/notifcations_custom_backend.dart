import 'package:instaflutter/core/model/notification_model.dart';
import 'package:instaflutter/instagram/ui/notifications/api/notifications_repository.dart';

class NotificationsCustomBackendUtils extends NotificationsRepository {
  @override
  Future<List<NotificationModel>> fetchNotifications(
      {required String userID, required int page, required int size}) {
    // TODO: implement fetchNotifications
    throw UnimplementedError();
  }

  @override
  Stream<List<NotificationModel>> listenToNotifications(
      {required String userID}) {
    // TODO: implement listenToNotifications
    throw UnimplementedError();
  }

  @override
  cleanNotificationsStreams() {
    // TODO: implement cleanNotificationsStreams
    throw UnimplementedError();
  }

  @override
  updateNotification({required String notificationID, required String userID}) {
    // TODO: implement updateNotification
    throw UnimplementedError();
  }
}
