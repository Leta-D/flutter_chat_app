import 'dart:io';

import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/instagram/model/instagram_profile_model.dart';
import 'package:instaflutter/instagram/ui/profile/display_users/display_users_bloc.dart';

abstract class ProfileRepository {
  /// Updates the [currentUser] object in the database.
  updateCurrentUser(User currentUser);

  /// this method is used to upload the user image to firestore
  /// @param image file to be uploaded to firestore
  /// @param userID the userID used as part of the image name on firestore
  /// @return the full download url used to view the image
  Future<String> uploadUserImageToServer(
      {required File image, required String userID});

  /// delete an image from remote storage using the [imageURL]
  deleteImageFromStorage(String imageURL);

  deleteUser({required User user});

  Future<InstagramProfileModel> fetchProfile({
    required String profileID,
    required String viewerID,
    int page = 0,
    int size = 0,
  });

  Future<List<User>> fetchOtherUserFriendships({
    required ScreenType type,
    required String viewerID,
    required String profileUserID,
    required int page,
    required int size,
  });

  Stream<List<User>> listenToOtherUserFriendships({
    required ScreenType type,
    required String viewerID,
    required String profileUserID,
  });

  cleanUsersStreams();
}
