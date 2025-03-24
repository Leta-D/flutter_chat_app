import 'package:instaflutter/core/model/contact_model.dart';
import 'package:instaflutter/core/model/user.dart';

abstract class ContactsRepository {
  Stream<List<ContactModel>> listenToFriendships(
      {required String currentUserID});

  Future<List<ContactModel>> fetchFriendships(
      {required String currentUserID, int page = 0, int size = 20});

  addUser(
      {required User currentUser,
      required User otherUser,
      required bool isSending});

  unfriendUser({required User currentUser, required User otherUser});

  Future<List<ContactModel>> searchContacts(
      {required String userID,
      required String query,
      required int page,
      required int size});

  disposeContactsStream();
}
