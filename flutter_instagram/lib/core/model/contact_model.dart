import 'user.dart';

class ContactModel {
  ContactType type;

  User user;

  ContactModel({this.type = ContactType.unknown, user}) : user = user ?? User();
}

enum ContactType { friend, pending, blocked, unknown, accept }
