import 'dart:io';

import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/instagram/model/instagram_profile_model.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_repository.dart';
import 'package:instaflutter/instagram/ui/profile/display_users/display_users_bloc.dart';

class ProfileCustomBackendUtils extends ProfileRepository {
  @override
  updateCurrentUser(User currentUser) {
    // TODO: implement updateCurrentUser
    throw UnimplementedError();
  }

  @override
  Future<String> uploadUserImageToServer(
      {required File image, required String userID}) {
    // TODO: implement uploadUserImageToServer
    throw UnimplementedError();
  }

  @override
  deleteImageFromStorage(String imageURL) {
    // TODO: implement deleteImageFromStorage
    throw UnimplementedError();
  }

  @override
  deleteUser({required User user}) {
    // TODO: implement deleteUser
    throw UnimplementedError();
  }

  @override
  Future<InstagramProfileModel> fetchProfile(
      {required String profileID,
      required String viewerID,
      int page = 0,
      int size = 0}) {
    // TODO: implement fetchProfile
    throw UnimplementedError();
  }

  @override
  cleanUsersStreams() {
    // TODO: implement cleanUsersStreams
    throw UnimplementedError();
  }

  @override
  Future<List<User>> fetchOtherUserFriendships(
      {required ScreenType type,
      required String viewerID,
      required String profileUserID,
      required int page,
      required int size}) {
    // TODO: implement fetchOtherUserFriendships
    throw UnimplementedError();
  }

  @override
  Stream<List<User>> listenToOtherUserFriendships(
      {required ScreenType type,
      required String viewerID,
      required String profileUserID}) {
    // TODO: implement listenToOtherUserFriendships
    throw UnimplementedError();
  }
}
