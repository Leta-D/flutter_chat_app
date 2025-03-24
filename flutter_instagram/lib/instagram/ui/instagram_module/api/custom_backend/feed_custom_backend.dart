import 'dart:io';

import 'package:instaflutter/core/model/media_container.dart';
import 'package:instaflutter/core/model/story_model.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_repository.dart';

class FeedCustomBackendUtils extends FeedRepository {
  @override
  publishPost(
      {required String authorID,
      required List<MediaContainer> postMedia,
      required String postLocation,
      required String postText}) {
    // TODO: implement publishPost
    throw UnimplementedError();
  }

  @override
  publishStory(
      {required File storyFile,
      required String storyType,
      required String authorID}) {
    // TODO: implement publishStory
    throw UnimplementedError();
  }

  @override
  Future<MediaContainer> uploadFeedImage({
    required File feedImage,
    required String uploadProgress,
    String? storagePath,
    bool compress = true,
  }) {
    // TODO: implement uploadFeedImage
    throw UnimplementedError();
  }

  @override
  Future<MediaContainer> uploadFeedVideo(
      {required File feedVideo,
      required File? feedVideoThumbnail,
      required String uploadProgress,
      String? storagePath}) {
    // TODO: implement uploadFeedVideo
    throw UnimplementedError();
  }

  @override
  cleanFeedStreams() {
    // TODO: implement cleanFeedStreams
    throw UnimplementedError();
  }

  @override
  Future<List<InstagramPostModel>> fetchPosts(
      {required String userID, required int page, required int size}) {
    // TODO: implement fetchPosts
    throw UnimplementedError();
  }

  @override
  Future<List<StoryModel>> fetchStories(
      {required String currentUserID, required int page, required int size}) {
    // TODO: implement fetchStories
    throw UnimplementedError();
  }

  @override
  Stream<List<InstagramPostModel>> listenToPosts({required String userID}) {
    // TODO: implement listenToPosts
    throw UnimplementedError();
  }

  @override
  Stream<List<StoryModel>> listenToStories({required String currentUserID}) {
    // TODO: implement listenToStories
    throw UnimplementedError();
  }

  @override
  deletePost({required String postID, required String authorID}) {
    // TODO: implement deletePost
    throw UnimplementedError();
  }

  @override
  addReaction(
      {required String postID,
      required String reaction,
      required String authorID}) {
    // TODO: implement addReaction
    throw UnimplementedError();
  }

  @override
  Future<List<InstagramPostModel>> fetchDiscoverFeedPosts(
      {required String currentUserID, required int page, required int size}) {
    // TODO: implement fetchDiscoverFeedPosts
    throw UnimplementedError();
  }

  @override
  cleanProfileFeedStreams() {
    // TODO: implement cleanProfileFeedStreams
    throw UnimplementedError();
  }

  @override
  Future<List<InstagramPostModel>> fetchProfileFeedPosts(
      {required String currentUserID,
      required String userID,
      required int page,
      required int size}) {
    // TODO: implement fetchProfileFeedPosts
    throw UnimplementedError();
  }

  @override
  Stream<List<InstagramPostModel>> listenToProfileFeedPosts(
      {required String currentUserID, required String userID}) {
    // TODO: implement listenToProfileFeedPosts
    throw UnimplementedError();
  }
}
