import 'package:instaflutter/core/model/contact_model.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/instagram/ui/contacts/api/contacts_repository.dart';

class ContactsCustomBackend extends ContactsRepository {
  @override
  Future<List<ContactModel>> searchContacts(
      {required String userID,
      required String query,
      required int page,
      required int size}) {
    // TODO: implement searchContacts
    throw UnimplementedError();
  }

  @override
  addUser(
      {required User currentUser,
      required User otherUser,
      required bool isSending}) {
    // TODO: implement addUser
    throw UnimplementedError();
  }

  @override
  unfriendUser({required User currentUser, required User otherUser}) {
    // TODO: implement unfriendUser
    throw UnimplementedError();
  }

  @override
  Future<List<ContactModel>> fetchFriendships(
      {required String currentUserID, int page = 0, int size = 20}) {
    // TODO: implement fetchFriendships
    throw UnimplementedError();
  }

  @override
  Stream<List<ContactModel>> listenToFriendships(
      {required String currentUserID}) {
    // TODO: implement listenToFriendships
    throw UnimplementedError();
  }

  @override
  disposeContactsStream() {
    // TODO: implement disposeContactsStream
    throw UnimplementedError();
  }
}
