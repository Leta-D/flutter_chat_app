import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/core/model/user.dart';

class NotificationModel {
  int createdAt;

  String body;

  String id;

  String type;
  bool seen;

  String title;

  String toUserID;

  User toUser;

  Map<String, dynamic> metadata;
  String notificationBody;

  NotificationModel({
    createdAt,
    this.body = '',
    this.id = '',
    this.type = '',
    this.seen = false,
    this.title = '',
    this.toUserID = '',
    this.notificationBody = '',
    toUser,
    this.metadata = const {},
  })  : createdAt = createdAt is int ? createdAt : Timestamp.now().seconds,
        toUser = toUser ?? User();

  factory NotificationModel.fromJson(Map<String, dynamic> parsedJson) {
    return NotificationModel(
        createdAt: parsedJson['createdAt'] is Timestamp
            ? (parsedJson['createdAt'] as Timestamp).seconds
            : parsedJson['createdAt'],
        body: parsedJson['body'] ?? '',
        id: parsedJson['id'] ?? '',
        seen: parsedJson['seen'] ?? false,
        title: parsedJson['title'] ?? '',
        toUserID: parsedJson['toUserID'] ?? '',
        metadata: parsedJson['metadata'] ?? {},
        type: parsedJson['type'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {
      'createdAt': createdAt,
      'body': body,
      'id': id,
      'seen': seen,
      'title': title,
      'toUserID': toUserID,
      'metadata': metadata,
      'type': type
    };
  }

  Map? initNotification() {
    Map? notificationMetaData;
    try {
      switch (type) {
        case 'chat_message':
          notificationBody = 'just sent you a private message.';
          notificationMetaData = metadata['channelID'];
          break;
        case 'dating_match':
          notificationBody = 'just matched with you.';
          notificationMetaData = metadata['fromUser'];
          break;
        case 'accept_friend':
          notificationBody = 'just Accepted your friend request.';
          notificationMetaData = metadata['fromUser'];
          break;
        case 'friend_request':
          notificationBody = 'just sent you a friend request.';
          notificationMetaData = metadata['fromUser'];
          break;
        case 'Notifications':
          notificationBody = 'shared your Notification.';
          notificationMetaData = metadata['fromUser'];
          break;
        case 'social_comment':
          notificationBody = 'commented on your Notification.';
          notificationMetaData = metadata['outBound'];
          break;
        case 'social_follow':
          notificationBody = 'just followed you.';
          notificationMetaData = metadata['fromUser'];
          break;
        case 'social_reaction':
          notificationBody = 'just reacted to your Notification.';
          notificationMetaData = metadata['outBound'];
          break;
        default:
          notificationBody = 'sent you a new notification.';
          break;
      }
    } catch (e, s) {
      debugPrint('NotificationModel.initNotification $e $s');
    }
    return notificationMetaData;
  }
}
