import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';

class InstagramUser extends User {
  int postCount;

  int mutualFriendshipCount;

  int inboundFriendshipCount;

  int outboundFriendshipCount;

  InstagramUser({
    email = '',
    userID = '',
    profilePictureURL = '',
    firstName = '',
    phoneNumber = '',
    lastName = '',
    active = false,
    this.postCount = 0,
    this.mutualFriendshipCount = 0,
    this.inboundFriendshipCount = 0,
    this.outboundFriendshipCount = 0,
    lastOnlineTimestamp,
    settings,
    pushToken = '',
  }) : super(
          firstName: firstName,
          lastName: lastName,
          userID: userID,
          active: active,
          email: email,
          pushToken: pushToken,
          phoneNumber: phoneNumber,
          profilePictureURL: profilePictureURL,
          settings: settings ?? UserSettings(),
          lastOnlineTimestamp: lastOnlineTimestamp is int
              ? lastOnlineTimestamp
              : Timestamp.now().seconds,
          appIdentifier: '$appName ${Platform.operatingSystem}',
        );

  factory InstagramUser.fromJson(Map<String, dynamic> parsedJson) {
    return InstagramUser(
      email: parsedJson['email'] ?? '',
      firstName: parsedJson['firstName'] ?? '',
      lastName: parsedJson['lastName'] ?? '',
      active: parsedJson['active'] ?? false,
      lastOnlineTimestamp: parsedJson['lastOnlineTimestamp'] is Timestamp
          ? (parsedJson['lastOnlineTimestamp'] as Timestamp).seconds
          : parsedJson['lastOnlineTimestamp'],
      settings: parsedJson.containsKey('settings')
          ? UserSettings.fromJson(parsedJson['settings'])
          : UserSettings(),
      phoneNumber: parsedJson['phoneNumber'] ?? '',
      userID: parsedJson['id'] ?? parsedJson['userID'] ?? '',
      profilePictureURL: parsedJson['profilePictureURL'] ?? '',
      pushToken: parsedJson['pushToken'] ?? '',
      postCount: parsedJson['postCount'] ?? 0,
      inboundFriendshipCount: parsedJson['inboundFriendshipCount'] ?? 0,
      mutualFriendshipCount: parsedJson['mutualFriendshipCount'] ?? 0,
      outboundFriendshipCount: parsedJson['outboundFriendshipCount'] ?? 0,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'settings': settings.toJson(),
      'phoneNumber': phoneNumber,
      'id': userID,
      'active': active,
      'lastOnlineTimestamp': lastOnlineTimestamp,
      'profilePictureURL': profilePictureURL,
      'appIdentifier': appIdentifier,
      'pushToken': pushToken,
      'postCount': postCount,
      'outboundFriendshipCount': outboundFriendshipCount,
      'mutualFriendshipCount': mutualFriendshipCount,
      'inboundFriendshipCount': inboundFriendshipCount,
    };
  }
}
