part of 'profile_bloc.dart';

abstract class ProfileState {}

class LoadingProfileState extends ProfileState {}

class UpdatedUserState extends ProfileState {
  InstagramUser updatedUser;

  UpdatedUserState({required this.updatedUser});
}

class ProfileReadyState extends ProfileState {
  InstagramProfileModel profileModel;

  ProfileReadyState({required this.profileModel});
}

class UploadingImageState extends ProfileState {}

class DeleteUserConfirmationState extends ProfileState {}

class UserDeletedState extends ProfileState {}

class ReauthRequiredState extends ProfileState {
  AuthProviders authProvider;

  ReauthRequiredState({required this.authProvider});
}

class NewProfilePostsPageState extends ProfileState {
  List<InstagramPostModel> newPage;
  int oldPageKey;

  NewProfilePostsPageState({required this.newPage, required this.oldPageKey});
}

class UpdateLiveProfilePostsState extends ProfileState {
  List<InstagramPostModel> livePosts;

  UpdateLiveProfilePostsState({required this.livePosts});
}

class ProfilePostsPageErrorState extends ProfileState {
  dynamic error;

  ProfilePostsPageErrorState({required this.error});
}
