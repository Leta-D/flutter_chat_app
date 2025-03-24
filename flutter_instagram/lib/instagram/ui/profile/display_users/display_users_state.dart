part of 'display_users_bloc.dart';

abstract class DisplayUsersState {}

class DisplayUsersInitial extends DisplayUsersState {}

class NewUsersPageState extends DisplayUsersState {
  List<User> newPage;
  int oldPageKey;

  NewUsersPageState({required this.newPage, required this.oldPageKey});
}

class UpdateLiveUsersState extends DisplayUsersState {
  List<User> liveUsers;

  UpdateLiveUsersState({required this.liveUsers});
}

class UsersPageErrorState extends DisplayUsersState {
  dynamic error;

  UsersPageErrorState({required this.error});
}
