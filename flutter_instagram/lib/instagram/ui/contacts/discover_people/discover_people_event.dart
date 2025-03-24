part of 'discover_people_bloc.dart';

abstract class DiscoverPeopleEvent {}

class ContactButtonClickEvent extends DiscoverPeopleEvent {
  ContactModel contact;

  ContactButtonClickEvent({required this.contact});
}

class ContactTapEvent extends DiscoverPeopleEvent {
  ContactModel contact;

  ContactTapEvent({required this.contact});
}

class SearchContactsEvent extends DiscoverPeopleEvent {
  String query;
  int page;
  int size;

  SearchContactsEvent({
    required this.query,
    required this.page,
    required this.size,
  });
}

class ToggleSearchEvent extends DiscoverPeopleEvent {
  bool searching;

  ToggleSearchEvent({required this.searching});
}
