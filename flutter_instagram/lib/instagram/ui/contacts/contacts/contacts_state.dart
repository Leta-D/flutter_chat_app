part of 'contacts_bloc.dart';

abstract class ContactsState {}

class ContactsInitial extends ContactsState {}

class UpdateLiveContactsState extends ContactsState {
  List<ContactModel> liveContacts;

  UpdateLiveContactsState({required this.liveContacts});
}

class ContactTapState extends ContactsState {
  ChannelDataModel channelDataModel;

  ContactTapState({required this.channelDataModel});
}

class SearchContactsResultState extends ContactsState {
  List<ContactModel> contactsQueryResult;

  SearchContactsResultState({required this.contactsQueryResult});
}

class FriendRequestSentState extends ContactsState {
  ContactModel contactModel;

  FriendRequestSentState({required this.contactModel});
}

class FriendRequestCanceledState extends ContactsState {
  ContactModel contactModel;

  FriendRequestCanceledState({required this.contactModel});
}

class FriendshipRemovedState extends ContactsState {
  ContactModel contactModel;

  FriendshipRemovedState({required this.contactModel});
}

class FriendRequestAcceptedState extends ContactsState {
  ContactModel contactModel;

  FriendRequestAcceptedState({required this.contactModel});
}

class NewContactsPageState extends ContactsState {
  List<ContactModel> newPage;
  int oldPageKey;

  NewContactsPageState({required this.newPage, required this.oldPageKey});
}

class PageErrorState extends ContactsState {
  dynamic error;

  PageErrorState({required this.error});
}
