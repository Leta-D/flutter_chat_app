import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/core/model/notification_model.dart';
import 'package:instaflutter/instagram/ui/notifications/api/notifications_repository.dart';
import 'package:instaflutter/constants.dart';

class NotificationsFirebaseUtils extends NotificationsRepository {
  FirebaseFunctions functions = FirebaseFunctions.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  List<StreamSubscription> notificationStreamSubs = [];

  @override
  Future<List<NotificationModel>> fetchNotifications(
      {required String userID, required int page, required int size}) async {
    HttpsCallableResult result = await functions
        .httpsCallable('listNotifications')
        .call({'userID': userID, 'page': page, 'size': size});
    if (result.data['success']) {
      List<NotificationModel> notificationsList = [];
      for (var notification in result.data['notifications']) {
        try {
          NotificationModel notificationsModel = NotificationModel.fromJson(
              Map<String, dynamic>.from(notification));
          notificationsList.add(notificationsModel);
        } catch (e, s) {
          debugPrint('NotificationsFirebaseUtils.fetchNotifications $e $s}');
        }
      }
      return notificationsList;
    } else {
      return [];
    }
  }

  @override
  Stream<List<NotificationModel>> listenToNotifications(
      {required String userID}) async* {
    StreamController<List<NotificationModel>> notificationsStream =
        StreamController<List<NotificationModel>>();
    var liveNotificationStreamSub = firestore
        .collection(notificationsCollection)
        .doc(userID)
        .collection(notificationsLiveCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshots) async {
      List<NotificationModel> notificationsList = [];
      for (var notification in snapshots.docs) {
        try {
          NotificationModel notificationModel =
              NotificationModel.fromJson(notification.data());
          notificationsList.add(notificationModel);
        } catch (e, s) {
          debugPrint('NotificationsFirebaseUtils.listenToNotifications $e, $s');
        }
      }
      notificationsStream.add(notificationsList);
    });
    notificationStreamSubs.add(liveNotificationStreamSub);
    yield* notificationsStream.stream;
  }

  @override
  cleanNotificationsStreams() async {
    for (var streamSub in notificationStreamSubs) {
      await streamSub.cancel();
    }
    notificationStreamSubs.clear();
  }

  @override
  updateNotification(
          {required String notificationID, required String userID}) async =>
      await functions.httpsCallable('updateNotification').call({
        'notificationID': notificationID,
        'userID': userID,
      });
}
