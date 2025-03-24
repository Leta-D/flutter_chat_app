import 'dart:async';
import 'dart:convert';
import 'package:instaflutter/constants.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:instaflutter/core/model/contact_model.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/contacts/api/contacts_repository.dart';

class ContactsFireStoreUtils extends ContactsRepository {
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  Reference storage = FirebaseStorage.instance.ref();
  FirebaseFunctions functions = FirebaseFunctions.instance;
  List<StreamSubscription> contactsStreams = [];

  @override
  unfriendUser({required User currentUser, required User otherUser}) async =>
      await functions.httpsCallable('unfriend').call(
          {'sourceUserID': currentUser.userID, 'destUserID': otherUser.userID});

  @override
  addUser(
      {required User currentUser,
      required User otherUser,
      required bool isSending}) async {
    await functions.httpsCallable('add').call(
        {'sourceUserID': currentUser.userID, 'destUserID': otherUser.userID});
    await sendNotification(
        otherUser.pushToken,
        currentUser.fullName(),
        isSending
            ? 'Sent you a friend request.'
            : 'Accepted your friend request.',
        null);
  }

  @override
  Future<List<ContactModel>> searchContacts(
      {required String userID,
      required String query,
      required int page,
      required int size}) async {
    HttpsCallableResult result = await FirebaseFunctions.instance
        .httpsCallable('searchUsers')
        .call({'userID': userID, 'keyword': query, 'page': page, 'size': size});

    if (result.data['success']) {
      List<ContactModel> contacts = [];
      for (var userJson in result.data['users']) {
        try {
          var user = User.fromJson(Map<String, dynamic>.from(userJson));
          contacts.add(ContactModel(user: user));
        } catch (e, s) {
          debugPrint('ContactsFireStoreUtils.searchContacts $e $s}');
        }
      }
      return contacts;
    }
    return [];
  }

  @override
  Future<List<ContactModel>> fetchFriendships(
      {required String currentUserID, int page = 0, int size = 20}) async {
    HttpsCallableResult result = await functions
        .httpsCallable('fetchFriendships')
        .call({'userID': currentUserID, 'page': page, 'size': size});
    if (result.data['success']) {
      List<ContactModel> contacts = [];
      for (var friendship in result.data['friendships']) {
        try {
          ContactType type = ContactType.unknown;
          switch (friendship['type']) {
            case 'outbound':
              type = ContactType.pending;
              break;
            case 'inbound':
              type = ContactType.accept;
              break;
            case 'reciprocal':
              type = ContactType.friend;
              break;
          }
          var user = InstagramUser.fromJson(
              Map<String, dynamic>.from(friendship['user']));
          contacts.add(ContactModel(user: user, type: type));
        } catch (e, s) {
          debugPrint('ContactsFireStoreUtils.fetchFriendships $e $s}');
        }
      }
      return contacts;
    }
    return [];
  }

  @override
  Stream<List<ContactModel>> listenToFriendships(
      {required String currentUserID}) async* {
    StreamController<List<ContactModel>> contactsStreamController =
        StreamController();
    var contactsStreamSub = firestore
        .collection(socialGraphCollection)
        .doc(currentUserID)
        .collection(friendshipLiveCollection)
        .snapshots()
        .listen((querySnapshot) {
      List<ContactModel> contactsList = [];
      for (var doc in querySnapshot.docs) {
        ContactType type = ContactType.unknown;
        switch (doc.data()['type']) {
          case 'outbound':
            type = ContactType.pending;
            break;
          case 'inbound':
            type = ContactType.accept;
            break;
          case 'reciprocal':
            type = ContactType.friend;
            break;
        }
        ContactModel contactModel = ContactModel(
            user: InstagramUser.fromJson(doc.data()['user']), type: type);
        contactsList.add(contactModel);
      }
      contactsStreamController.add(contactsList);
    });

    contactsStreams.add(contactsStreamSub);
    yield* contactsStreamController.stream;
  }

  @override
  disposeContactsStream() async {
    for (var streamSub in contactsStreams) {
      await streamSub.cancel();
    }
    contactsStreams.clear();
  }
}

sendNotification(String token, String title, String body,
    Map<String, dynamic>? payload) async {
  await http.post(
    Uri.parse('https://fcm.googleapis.com/fcm/send'),
    headers: <String, String>{
      'Content-Type': 'application/json',
      'Authorization': 'key=$serverKey',
    },
    body: jsonEncode(
      <String, dynamic>{
        'notification': <String, dynamic>{'body': body, 'title': title},
        'priority': 'high',
        'data': payload ?? <String, dynamic>{},
        'to': token
      },
    ),
  );
}
