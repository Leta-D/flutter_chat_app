part of 'display_users_bloc.dart';

abstract class DisplayUsersEvent {}

class FetchUsersPageEvent extends DisplayUsersEvent {
  int page;
  int size;

  FetchUsersPageEvent({required this.page, required this.size});
}
