part of 'discover_people_bloc.dart';

abstract class DiscoverPeopleState {}

class DiscoverPeopleInitial extends DiscoverPeopleState {}

class ContactTapState extends DiscoverPeopleState {
  ChannelDataModel channelDataModel;

  ContactTapState({required this.channelDataModel});
}

class SearchContactsResultState extends DiscoverPeopleState {
  List<ContactModel> contactsQueryResult;

  SearchContactsResultState({required this.contactsQueryResult});
}

class FriendRequestSentState extends DiscoverPeopleState {
  ContactModel contactModel;

  FriendRequestSentState({required this.contactModel});
}

class FriendRequestCanceledState extends DiscoverPeopleState {
  ContactModel contactModel;

  FriendRequestCanceledState({required this.contactModel});
}

class LoadingSearchResultState extends DiscoverPeopleState {}

class ToggleSearchState extends DiscoverPeopleState {
  bool searching;

  ToggleSearchState({required this.searching});
}
