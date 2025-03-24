// ignore_for_file: unused_import

import 'package:instaflutter/instagram/ui/instagram_module/api/custom_backend/feed_custom_backend.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/firebase/feed_firebase.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/local/feed_local_data.dart';

/// Uncomment these if you want to remove firebase and add local data:
// var feedApiManager = FeedLocalData();

/// Uncomment these if you want to remove firebase and add your own custom backend:
// var feedApiManager = FeedCustomBackendUtils();

/// Remove these lines if you want to remove firebase and add your own custom backend:
var feedApiManager = FeedFirebaseUtils();
