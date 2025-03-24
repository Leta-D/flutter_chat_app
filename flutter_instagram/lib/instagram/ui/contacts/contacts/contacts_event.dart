part of 'contacts_bloc.dart';

abstract class ContactsEvent {}

class SearchContactsEvent extends ContactsEvent {
  String query;
  List<ContactModel> contacts;

  SearchContactsEvent({required this.query, required this.contacts});
}

class ContactButtonClickEvent extends ContactsEvent {
  ContactModel contact;

  ContactButtonClickEvent({required this.contact});
}

class ContactTapEvent extends ContactsEvent {
  ContactModel contact;

  ContactTapEvent({required this.contact});
}

class FetchContactsPageEvent extends ContactsEvent {
  int page;
  int size;
  Completer<List<ContactModel>>? completer;

  FetchContactsPageEvent(
      {required this.page, required this.size, this.completer});
}
