part of 'notifications_bloc.dart';

abstract class NotificationsState {}

class NotificationsInitial extends NotificationsState {}

class NewNotificationsPageState extends NotificationsState {
  List<NotificationModel> newPage;
  int oldPageKey;

  NewNotificationsPageState({required this.newPage, required this.oldPageKey});
}

class UpdateLiveNotificationsState extends NotificationsState {
  List<NotificationModel> liveNotifications;

  UpdateLiveNotificationsState({required this.liveNotifications});
}

class NotificationsPageErrorState extends NotificationsState {
  dynamic error;

  NotificationsPageErrorState({required this.error});
}

class UpdatedNotificationState extends NotificationsState {
  String notificationID;

  UpdatedNotificationState({required this.notificationID});
}
