part of 'create_group_bloc.dart';

abstract class CreateGroupState {}

class CreateGroupInitial extends CreateGroupState {}

class LoadingSearchResultState extends CreateGroupState {}

class NewUsersPageState extends CreateGroupState {
  List<User> newUsersPage;

  NewUsersPageState(this.newUsersPage);
}

class UserSelectedState extends CreateGroupState {
  List<User> selectedUsers;

  UserSelectedState({required this.selectedUsers});
}

class SearchUsersResultState extends CreateGroupState {
  List<User> friendsQueryResult;

  SearchUsersResultState({required this.friendsQueryResult});
}

class NewFriendsPageState extends CreateGroupState {
  List<User> newPage;
  int oldPageKey;

  NewFriendsPageState({required this.newPage, required this.oldPageKey});
}

class UpdateLiveFriendsState extends CreateGroupState {
  List<User> liveFriends;

  UpdateLiveFriendsState({required this.liveFriends});
}

class FriendsPageErrorState extends CreateGroupState {
  dynamic error;

  FriendsPageErrorState({required this.error});
}
