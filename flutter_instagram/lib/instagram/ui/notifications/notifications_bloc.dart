// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/core/model/notification_model.dart';
import 'package:instaflutter/instagram/ui/notifications/api/notifications_repository.dart';

part 'notifications_event.dart';

part 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  final NotificationsRepository notificationsRepository;
  final String userID;
  StreamSubscription? notificationsStreamSub;

  NotificationsBloc({
    required this.notificationsRepository,
    required this.userID,
  }) : super(NotificationsInitial()) {
    on<FetchNotificationsPageEvent>((event, emit) async {
      try {
        if (event.page == -1) {
          notificationsStreamSub = notificationsRepository
              .listenToNotifications(userID: userID)
              .listen((listOfLiveNotifications) {
            updateLiveNotifications(listOfLiveNotifications);
          });
        } else {
          List<NotificationModel> newNotificationsPage =
              await notificationsRepository.fetchNotifications(
                  userID: userID, page: event.page, size: event.size);
          emit(NewNotificationsPageState(
              newPage: newNotificationsPage, oldPageKey: event.page));
        }
      } catch (e, s) {
        debugPrint('NotificationsBloc.NotificationsBloc $e $s');
        emit(NotificationsPageErrorState(error: e));
      }
    });

    on<UpdateNotificationEvent>((event, emit) async {
      await notificationsRepository.updateNotification(
          notificationID: event.notificationID, userID: userID);
      emit(UpdatedNotificationState(notificationID: event.notificationID));
    });
  }

  @override
  Future<void> close() async {
    await notificationsRepository.cleanNotificationsStreams();
    notificationsStreamSub?.cancel();
    super.close();
  }

  updateLiveNotifications(List<NotificationModel> listOfLiveNotifications) =>
      emit(UpdateLiveNotificationsState(
          liveNotifications: listOfLiveNotifications));
}
