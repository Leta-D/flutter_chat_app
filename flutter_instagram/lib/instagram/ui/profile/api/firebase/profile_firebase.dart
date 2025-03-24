import 'dart:async';
import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/instagram/model/instagram_profile_model.dart';
import 'package:instaflutter/instagram/ui/auth/reauth_user/reauth_user_bloc.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_repository.dart';
import 'package:instaflutter/instagram/ui/profile/display_users/display_users_bloc.dart';
import 'package:path/path.dart' as path;

class ProfileFirebaseUtils extends ProfileRepository {
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  FirebaseFunctions functions = FirebaseFunctions.instance;
  Reference storage = FirebaseStorage.instance.ref();
  List<StreamSubscription> usersStreamSubs = [];

  @override
  updateCurrentUser(User currentUser) async => await firestore
      .collection(usersCollection)
      .doc(currentUser.userID)
      .set(currentUser.toJson(), SetOptions(merge: true));

  @override
  Future<String> uploadUserImageToServer(
      {required File image, required String userID}) async {
    File compressedImage = await _compressImage(image);
    Reference upload = storage.child('images/$userID.png');
    UploadTask uploadTask = upload.putFile(compressedImage);
    var downloadUrl =
        await (await uploadTask.whenComplete(() {})).ref.getDownloadURL();
    return downloadUrl.toString();
  }

  /// compress image file to make it load faster but with lower quality,
  /// change the quality parameter to control the quality of the image after
  /// being compressed(100 = max quality - 0 = low quality)
  /// @param file the image file that will be compressed
  /// @return File a new compressed file with smaller size
  Future<File> _compressImage(File file) async {
    final dir = path.dirname(file.path);
    final targetPath = path.join(dir, 'compressed_${path.basename(file.path)}');

    final result = await FlutterImageCompress.compressAndGetFile(
      file.path,
      targetPath,
      quality: 25
    );

    return File(result?.path ?? file.path);
  }

  @override
  deleteImageFromStorage(String imageURL) async {
    var fileUrl = Uri.decodeFull(path.basename(imageURL))
        .replaceAll(RegExp(r'(\?alt).*'), '');
    await storage.child(fileUrl).delete();
  }

  Future<AuthProviders?> getUserAuthProvider() async {
    AuthProviders? authProvider;

    List<auth.UserInfo> userInfoList =
        auth.FirebaseAuth.instance.currentUser?.providerData ?? [];
    await Future.forEach(userInfoList, (auth.UserInfo info) {
      if (info.providerId == 'password') {
        authProvider = AuthProviders.password;
      } else if (info.providerId == 'phone') {
        authProvider = AuthProviders.phone;
      }
    });
    return authProvider;
  }

  @override
  deleteUser({required User user}) {
    throw UnimplementedError();
  }

  @override
  Future<InstagramProfileModel> fetchProfile(
      {required String profileID,
      required String viewerID,
      int page = 0,
      int size = 0}) async {
    var result = await functions.httpsCallable('fetchProfile').call({
      'profileID': profileID,
      'viewerID': viewerID,
      'page': page,
      'size': size,
    });
    if (result.data['success']) {
      try {
        return InstagramProfileModel.fromJson(
            Map<String, dynamic>.from(result.data['profileData']));
      } catch (e, s) {
        debugPrint('ProfileFirebaseUtils.fetchProfile $e $s');
        return InstagramProfileModel();
      }
    } else {
      return InstagramProfileModel();
    }
  }

  @override
  cleanUsersStreams() async {
    for (var streamSub in usersStreamSubs) {
      await streamSub.cancel();
    }
    usersStreamSubs.clear();
  }

  @override
  Future<List<User>> fetchOtherUserFriendships(
      {required ScreenType type,
      required String viewerID,
      required String profileUserID,
      required int page,
      required int size}) async {
    var result =
        await functions.httpsCallable('fetchOtherUserFriendships').call({
      'viewerID': viewerID,
      'userID': profileUserID,
      'type': type.name,
      'page': page,
      'size': size,
    });
    if (result.data['success']) {
      List<User> users = [];
      for (var friendship in result.data['friendships']) {
        try {
          User userModel =
              User.fromJson(Map<String, dynamic>.from(friendship['user']));
          users.add(userModel);
        } catch (e, s) {
          debugPrint('ProfileFirebaseUtils.fetchOtherUserFriendships $e $s');
        }
      }
      return users;
    } else {
      return [];
    }
  }

  @override
  Stream<List<User>> listenToOtherUserFriendships(
      {required ScreenType type,
      required String viewerID,
      required String profileUserID}) async* {
    StreamController<List<User>> usersStream = StreamController();
    var collectionName = type == ScreenType.inbound
        ? inboundLiveCollection
        : outboundLiveCollection;
    var liveUsersStreamSub = firestore
        .collection(socialGraphCollection)
        .doc(profileUserID)
        .collection(collectionName)
        .snapshots()
        .listen((snapshots) async {
      List<User> usersList = [];
      for (var user in snapshots.docs) {
        try {
          User userModel = User.fromJson(user.data());
          usersList.add(userModel);
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.listenToOtherUserFriendships $e, $s');
        }
      }
      usersStream.add(usersList);
    });
    usersStreamSubs.add(liveUsersStreamSub);
    yield* usersStream.stream;
  }
}
