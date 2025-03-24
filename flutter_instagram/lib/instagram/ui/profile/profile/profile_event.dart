part of 'profile_bloc.dart';

abstract class ProfileEvent {}

class RetrieveLostDataEvent extends ProfileEvent {}

class ChooseImageFromGalleryEvent extends ProfileEvent {}

class CaptureImageByCameraEvent extends ProfileEvent {}

class UpdateUserImageEvent extends ProfileEvent {
  File imageFile;

  UpdateUserImageEvent(this.imageFile);
}

class DeleteUserImageEvent extends ProfileEvent {}

class InvalidateUserObjectEvent extends ProfileEvent {
  InstagramUser newUser;

  InvalidateUserObjectEvent({required this.newUser});
}

class TryToDeleteUserEvent extends ProfileEvent {}

class DeleteUserConfirmedEvent extends ProfileEvent {}

class FetchProfileEvent extends ProfileEvent {
  String profileID;
  String viewerID;

  FetchProfileEvent({required this.profileID, required this.viewerID});
}

class FetchProfilePostsPageEvent extends ProfileEvent {
  String profileID;
  int page;
  int size;

  FetchProfilePostsPageEvent(
      {required this.profileID, required this.page, required this.size});
}
