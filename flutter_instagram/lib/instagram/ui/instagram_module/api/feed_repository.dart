import 'dart:io';

import 'package:instaflutter/core/model/media_container.dart';
import 'package:instaflutter/core/model/story_model.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';

abstract class FeedRepository {
  Future<MediaContainer> uploadFeedImage({
    required File feedImage,
    required String uploadProgress,
    String? storagePath,
    bool compress = true,
  });

  Future<MediaContainer> uploadFeedVideo({
    required File feedVideo,
    required File? feedVideoThumbnail,
    required String uploadProgress,
    String? storagePath,
  });

  publishPost({
    required String authorID,
    required List<MediaContainer> postMedia,
    required String postLocation,
    required String postText,
  });

  publishStory({
    required File storyFile,
    required String storyType,
    required String authorID,
  });

  Stream<List<StoryModel>> listenToStories({required String currentUserID});

  Future<List<StoryModel>> fetchStories({
    required String currentUserID,
    required int page,
    required int size,
  });

  Stream<List<InstagramPostModel>> listenToPosts({required String userID});

  Future<List<InstagramPostModel>> fetchPosts({
    required String userID,
    required int page,
    required int size,
  });

  cleanFeedStreams();

  deletePost({required String postID, required String authorID});

  addReaction({
    required String postID,
    required String reaction,
    required String authorID,
  });

  Future<List<InstagramPostModel>> fetchDiscoverFeedPosts({
    required String currentUserID,
    required int page,
    required int size,
  });

  Stream<List<InstagramPostModel>> listenToProfileFeedPosts({
    required String currentUserID,
    required String userID,
  });

  Future<List<InstagramPostModel>> fetchProfileFeedPosts({
    required String currentUserID,
    required String userID,
    required int page,
    required int size,
  });

  cleanProfileFeedStreams();
}
