part of 'create_group_bloc.dart';

abstract class CreateGroupEvent {}

class FetchFriendsPageEvent extends CreateGroupEvent {
  int page;
  int size;

  FetchFriendsPageEvent({required this.page, required this.size});
}

class UserSelectedEvent extends CreateGroupEvent {
  User user;

  UserSelectedEvent({required this.user});
}

class UserRemovedEvent extends CreateGroupEvent {
  User user;

  UserRemovedEvent({required this.user});
}

class SearchFriendsEvent extends CreateGroupEvent {
  String query;
  List<User> friends;

  SearchFriendsEvent({required this.query, required this.friends});
}
