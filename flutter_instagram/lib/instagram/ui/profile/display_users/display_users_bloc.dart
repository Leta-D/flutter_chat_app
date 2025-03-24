// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_repository.dart';
import 'package:instaflutter/core/model/user.dart';
part 'display_users_event.dart';

part 'display_users_state.dart';

enum ScreenType { inbound, outbound }

class DisplayUsersBloc extends Bloc<DisplayUsersEvent, DisplayUsersState> {
  final ProfileRepository profileRepository;
  final String currentUserID;
  final String profileUserID;
  final ScreenType type;
  StreamSubscription? usersStreamSub;

  DisplayUsersBloc({
    required this.profileRepository,
    required this.currentUserID,
    required this.profileUserID,
    required this.type,
  }) : super(DisplayUsersInitial()) {
    on<FetchUsersPageEvent>((event, emit) async {
      try {
        if (event.page == -1) {
          usersStreamSub = profileRepository
              .listenToOtherUserFriendships(
                  type: type,
                  viewerID: currentUserID,
                  profileUserID: profileUserID)
              .listen((listOfLiveUsers) {
            updateLiveUsers(listOfLiveUsers);
          });
        } else {
          List<User> newUsersPage =
              await profileRepository.fetchOtherUserFriendships(
                  type: type,
                  viewerID: currentUserID,
                  profileUserID: profileUserID,
                  page: event.page,
                  size: event.size);
          emit(
              NewUsersPageState(newPage: newUsersPage, oldPageKey: event.page));
        }
      } catch (e, s) {
        debugPrint('DisplayUsersBloc.DisplayUsersBloc $e $s');
        emit(UsersPageErrorState(error: e));
      }
    });
  }

  @override
  Future<void> close() async {
    await profileRepository.cleanUsersStreams();
    usersStreamSub?.cancel();
    super.close();
  }

  updateLiveUsers(List<User> listOfLiveUsers) =>
      emit(UpdateLiveUsersState(liveUsers: listOfLiveUsers));
}
