import 'package:instaflutter/instagram/model/instagram_user.dart';

class InstagramProfileModel {
  InstagramUser profileUser;
  bool success;
  bool moreFriendsAvailable;
  String actionButtonType;

  String getActionButtonText() {
    switch (actionButtonType) {
      case 'settings':
        return 'Profile Settings';
      case 'message':
        return 'Send Message';
      case 'add':
        return 'Follow';
      default:
        return 'Profile Settings';
    }
  }

  InstagramProfileModel(
      {profileUser,
      this.success = false,
      this.moreFriendsAvailable = false,
      this.actionButtonType = 'settings'})
      : profileUser = profileUser ?? InstagramUser();

  factory InstagramProfileModel.fromJson(Map<String, dynamic> parsedJson) {
    return InstagramProfileModel(
      profileUser:
          InstagramUser.fromJson(Map<String, dynamic>.from(parsedJson['user'])),
      success: parsedJson['success'] ?? false,
      moreFriendsAvailable: parsedJson['moreFriendsAvailable'] ?? false,
      actionButtonType: parsedJson['actionButtonType'] ?? 'settings',
    );
  }
}
