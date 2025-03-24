// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/core/ui/chat/api/chat_repository.dart';

part 'create_group_event.dart';

part 'create_group_state.dart';

class CreateGroupBloc extends Bloc<CreateGroupEvent, CreateGroupState> {
  final ChatRepository chatRepository;
  final User currentUser;
  List<User> selectedUsers = [];
  StreamSubscription? usersStreamSub;

  CreateGroupBloc({required this.chatRepository, required this.currentUser})
      : super(CreateGroupInitial()) {
    on<FetchFriendsPageEvent>((event, emit) async {
      try {
        if (event.page == -1) {
          usersStreamSub = chatRepository
              .listenToFriends(currentUserID: currentUser.userID)
              .listen((listOfLiveFriends) {
            updateLiveFriends(listOfLiveFriends);
          });
        } else {
          List<User> newFriendsPage = await chatRepository.fetchFriends(
              currentUserID: currentUser.userID,
              page: event.page,
              size: event.size);
          emit(NewFriendsPageState(
              newPage: newFriendsPage, oldPageKey: event.page));
        }
      } catch (e, s) {
        debugPrint('CreateGroupBloc.CreateGroupBloc $e $s');
        emit(FriendsPageErrorState(error: e));
      }
    });
    on<SearchFriendsEvent>((event, emit) {
      if (event.query.isEmpty) {
        emit(SearchUsersResultState(friendsQueryResult: []));
      } else {
        List<User> friendsSearchResult = [];

        for (var friend in event.friends) {
          if (friend
              .fullName()
              .toLowerCase()
              .contains(event.query.toLowerCase())) {
            friendsSearchResult.add(friend);
          }
        }

        emit(SearchUsersResultState(friendsQueryResult: friendsSearchResult));
      }
    });
    on<UserSelectedEvent>((event, emit) {
      selectedUsers.add(event.user);
      emit(UserSelectedState(selectedUsers: selectedUsers));
    });

    on<UserRemovedEvent>((event, emit) {
      selectedUsers.remove(event.user);
      emit(UserSelectedState(selectedUsers: selectedUsers));
    });
  }

  @override
  Future<void> close() async {
    chatRepository.cleanConversationStreams();
    usersStreamSub?.cancel();
    super.close();
  }

  updateLiveFriends(List<User> listOfLiveFriends) =>
      emit(UpdateLiveFriendsState(liveFriends: listOfLiveFriends));
}
