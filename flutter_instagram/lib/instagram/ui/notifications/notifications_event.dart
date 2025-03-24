part of 'notifications_bloc.dart';

abstract class NotificationsEvent {}

class FetchNotificationsPageEvent extends NotificationsEvent {
  int page;
  int size;

  FetchNotificationsPageEvent({required this.page, required this.size});
}

class UpdateNotificationEvent extends NotificationsEvent {
  String notificationID;

  UpdateNotificationEvent({required this.notificationID});
}
