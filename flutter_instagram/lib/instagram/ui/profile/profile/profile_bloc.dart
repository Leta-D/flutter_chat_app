// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/instagram/model/instagram_profile_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/auth/reauth_user/reauth_user_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_repository.dart';
import 'package:instaflutter/instagram/ui/profile/api/firebase/profile_firebase.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_repository.dart';

part 'profile_event.dart';

part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ImagePicker _imagePicker = ImagePicker();
  final ProfileRepository profileRepository;
  final FeedRepository feedRepository;
  InstagramUser currentUser;
  StreamSubscription? postsStreamSub;

  ProfileBloc({
    required this.currentUser,
    required this.profileRepository,
    required this.feedRepository,
  }) : super(LoadingProfileState()) {
    on<FetchProfileEvent>((event, emit) async {
      emit(LoadingProfileState());
      InstagramProfileModel profileModel = await profileRepository.fetchProfile(
          profileID: event.profileID, viewerID: event.viewerID);
      emit(ProfileReadyState(profileModel: profileModel));
    });

    on<FetchProfilePostsPageEvent>((event, emit) async {
      try {
        if (event.page == -1) {
          postsStreamSub = feedRepository
              .listenToProfileFeedPosts(
                  userID: event.profileID, currentUserID: currentUser.userID)
              .listen((listOfLivePosts) {
            updateLiveProfilePosts(listOfLivePosts);
          });
        } else {
          List<InstagramPostModel> newPostsPage =
              await feedRepository.fetchProfileFeedPosts(
                  currentUserID: currentUser.userID,
                  userID: event.profileID,
                  page: event.page,
                  size: event.size);
          emit(NewProfilePostsPageState(
              newPage: newPostsPage, oldPageKey: event.page));
        }
      } catch (e, s) {
        debugPrint('ProfileBloc.ProfileBloc $e $s');
        emit(ProfilePostsPageErrorState(error: e));
      }
    });

    on<RetrieveLostDataEvent>((event, emit) async {
      final LostDataResponse response = await _imagePicker.retrieveLostData();
      if (response.file != null) {
        add(UpdateUserImageEvent(File(response.file!.path)));
      }
    });

    on<ChooseImageFromGalleryEvent>((event, emit) async {
      XFile? xImage = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (xImage != null) {
        add(UpdateUserImageEvent(File(xImage.path)));
      }
    });

    on<CaptureImageByCameraEvent>((event, emit) async {
      XFile? xImage = await _imagePicker.pickImage(source: ImageSource.camera);
      if (xImage != null) {
        add(UpdateUserImageEvent(File(xImage.path)));
      }
    });

    on<UpdateUserImageEvent>((event, emit) async {
      emit(UploadingImageState());
      currentUser.profilePictureURL =
          await profileRepository.uploadUserImageToServer(
              image: event.imageFile, userID: currentUser.userID);
      await profileRepository.updateCurrentUser(currentUser);
      emit(UpdatedUserState(updatedUser: currentUser));
    });

    on<DeleteUserImageEvent>((event, emit) async {
      await profileRepository
          .deleteImageFromStorage(currentUser.profilePictureURL);
      currentUser.profilePictureURL = '';
      await profileRepository.updateCurrentUser(currentUser);
      emit(UpdatedUserState(updatedUser: currentUser));
    });
    on<InvalidateUserObjectEvent>((event, emit) {
      currentUser = event.newUser;
      emit(UpdatedUserState(updatedUser: event.newUser));
    });

    on<TryToDeleteUserEvent>((event, emit) async {
      if (profileRepository is ProfileFirebaseUtils) {
        AuthProviders? authProvider =
            await (profileRepository as ProfileFirebaseUtils)
                .getUserAuthProvider();
        emit(ReauthRequiredState(authProvider: authProvider!));
      } else {
        emit(DeleteUserConfirmationState());
      }
    });
    on<DeleteUserConfirmedEvent>((event, emit) async {
      await profileRepository.deleteUser(user: currentUser);
      emit(UserDeletedState());
    });
  }

  updateLiveProfilePosts(List<InstagramPostModel> listOfLivePosts) =>
      emit(UpdateLiveProfilePostsState(livePosts: listOfLivePosts));

  @override
  Future<void> close() async {
    await feedRepository.cleanProfileFeedStreams();
    postsStreamSub?.cancel();
    super.close();
  }
}
