// ignore_for_file: unused_import

import 'package:instaflutter/instagram/ui/contacts/api/custom_backend/contacts_custom_backend.dart';
import 'package:instaflutter/instagram/ui/contacts/api/firebase/contacts_firebase.dart';
import 'package:instaflutter/instagram/ui/contacts/api/local/contacts_local_data.dart';

/// Uncomment these if you want to remove firebase and add local data:
// var contactsApiManager = ContactsLocalData();

/// Uncomment these if you want to remove firebase and add your own custom backend:
// var contactsApiManager = ContactsCustomBackend();

/// Remove these lines if you want to remove firebase and add your own custom backend:
var contactsApiManager = ContactsFireStoreUtils();
