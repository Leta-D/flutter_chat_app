import 'package:instaflutter/core/model/notification_model.dart';
import 'package:instaflutter/constants.dart';

class NotificationsDataFactory {
  List<NotificationModel> liveNotifications = [];
  List<NotificationModel> historicalNotifications = [];

  NotificationsDataFactory(
      {this.liveNotifications = const [], historicalNotifications})
      : historicalNotifications = historicalNotifications ?? [];

  set newLiveNotifications(List<NotificationModel> value) {
    if (value.length == liveCollectionLimit) {
      historicalNotifications.insertAll(0, liveNotifications);
      historicalNotifications.removeWhere((element) => value
          .where((liveElement) => liveElement.id == element.id)
          .isNotEmpty);
    }
    liveNotifications = value;
  }

  appendHistoricalNotifications(List<NotificationModel> value) {
    historicalNotifications.removeWhere((element) =>
        value.where((liveElement) => liveElement.id == element.id).isNotEmpty);
    historicalNotifications.addAll(value);
  }

  List<NotificationModel> getAllNotifications() =>
      [...liveNotifications + historicalNotifications];
}
