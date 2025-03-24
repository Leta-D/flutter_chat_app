import 'package:collection/collection.dart';
import 'package:instaflutter/core/model/contact_model.dart';

class ContactsDataFactory {
  List<ContactModel> liveContacts = [];
  List<ContactModel> historicalContacts = [];

  ContactsDataFactory({this.liveContacts = const [], historicalContacts})
      : historicalContacts = historicalContacts ?? [];

  set newLiveContacts(List<ContactModel> value) {
    historicalContacts.removeWhere((element) => value
        .where((liveElement) => liveElement.user.userID == element.user.userID)
        .isNotEmpty);
    liveContacts = value;
  }

  appendHistoricalContacts(List<ContactModel> value) {
    historicalContacts.removeWhere((element) => value
        .where((liveElement) => liveElement.user.userID == element.user.userID)
        .isNotEmpty);
    historicalContacts.addAll(value);
  }

  List<ContactModel> getAllContacts() => [...liveContacts + historicalContacts];

  filterContacts(String userID) {
    historicalContacts.removeWhere((element) => element.user.userID == userID);
  }

  acceptContact(String userID) {
    historicalContacts
        .firstWhereOrNull((element) => element.user.userID == userID)
        ?.type = ContactType.friend;
  }
}
