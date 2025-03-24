// ignore_for_file: unused_import

import 'package:instaflutter/core/utils/social_comments/api/custom_backend/comments_custom_backend.dart';
import 'package:instaflutter/core/utils/social_comments/api/firebase/comments_firebase.dart';
import 'package:instaflutter/core/utils/social_comments/api/local/comments_local_data.dart';

/// Uncomment these if you want to remove firebase and add local data:
// var commentsApiManager = CommentsLocalData();

/// Uncomment these if you want to remove firebase and add your own custom backend:
// var commentsApiManager = CommentsCustomBackend();

/// Remove these lines if you want to remove firebase and add your own custom backend:
var commentsApiManager = CommentsFireStoreUtils();
