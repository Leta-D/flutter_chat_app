// ignore_for_file: unused_import

import 'package:instaflutter/instagram/ui/notifications/api/custom_backend/notifcations_custom_backend.dart';
import 'package:instaflutter/instagram/ui/notifications/api/firebase/notifications_firebase.dart';
import 'package:instaflutter/instagram/ui/notifications/api/local/notifications_local_data.dart';

/// Uncomment these if you want to remove firebase and add local data:
// var notificationsApiManager = NotificationsLocalData();

/// Uncomment these if you want to remove firebase and add your own custom backend:
// var notificationsApiManager = NotificationsCustomBackendUtils();

/// Remove these lines if you want to remove firebase and add your own custom backend:
var notificationsApiManager = NotificationsFirebaseUtils();
