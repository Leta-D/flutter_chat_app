// ignore_for_file: body_might_complete_normally_catch_error

import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as path;
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/media_container.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/core/model/story_model.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_repository.dart';
import 'package:uuid/uuid.dart';
import 'package:video_compress/video_compress.dart';

class FeedFirebaseUtils extends FeedRepository {
  FirebaseMessaging firebaseMessaging = FirebaseMessaging.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  FirebaseFunctions functions = FirebaseFunctions.instance;
  Reference storage = FirebaseStorage.instance.ref();

  List<StreamSubscription> feedStreamSubs = [];
  List<StreamSubscription> profileFeedStreamSubs = [];

  @override
  Future<MediaContainer> uploadFeedImage(
      {required File feedImage,
      required String uploadProgress,
      String? storagePath,
      bool compress = true}) async {
    var uniqueID = const Uuid().v4();
    File compressedImage = await compressImage(feedImage);
    Reference upload = storage
        .child(storagePath ?? 'flutter/social_network/images/$uniqueID.png');
    UploadTask uploadTask =
        upload.putFile(compress ? compressedImage : feedImage);
    uploadTask.snapshotEvents.listen((event) {
      updateProgress('{} Uploading image {} / {} KB'.tr(args: [
        uploadProgress,
        ((event.bytesTransferred.toDouble() / 1000).toStringAsFixed(2)),
        '${(event.totalBytes.toDouble() / 1000).toStringAsFixed(2)} '
      ]));
    });
    uploadTask.whenComplete(() {}).catchError((onError) {
      debugPrint((onError as PlatformException).message);
    });
    var storageRef = (await uploadTask.whenComplete(() {})).ref;
    var downloadUrl = await storageRef.getDownloadURL();
    return MediaContainer(mime: 'image', url: downloadUrl.toString());
  }

  @override
  uploadFeedVideo({
    required File feedVideo,
    required File? feedVideoThumbnail,
    required String uploadProgress,
    String? storagePath,
  }) async {
    var uniqueID = const Uuid().v4();
    File compressedVideo = await _compressVideo(feedVideo);
    Reference upload = storage
        .child(storagePath ?? 'flutter/social_network/videos/$uniqueID.mp4');
    SettableMetadata metadata = SettableMetadata(contentType: 'video');
    UploadTask uploadTask = upload.putFile(compressedVideo, metadata);
    uploadTask.snapshotEvents.listen((event) {
      updateProgress('{} Uploading video {} / {} KB'.tr(args: [
        uploadProgress,
        ((event.bytesTransferred.toDouble() / 1000).toStringAsFixed(2)),
        '${(event.totalBytes.toDouble() / 1000).toStringAsFixed(2)} '
      ]));
    });
    var storageRef = (await uploadTask.whenComplete(() {})).ref;
    var downloadUrl = await storageRef.getDownloadURL();
    String? thumbnailDownloadUrl;
    if (feedVideoThumbnail != null) {
      thumbnailDownloadUrl = await uploadFeedVideoThumbnail(feedVideoThumbnail);
    }

    return MediaContainer(
        url: downloadUrl.toString(),
        mime: 'video',
        thumbnailURL: thumbnailDownloadUrl);
  }

  Future<String> uploadFeedVideoThumbnail(File file) async {
    try {
      var uniqueID = const Uuid().v4();
      File compressedImage = await compressImage(file);
      Reference upload = storage
          .child('flutter/social_network/video_thumbnails/$uniqueID.png');
      UploadTask uploadTask = upload.putFile(compressedImage);
      var downloadUrl =
          await (await uploadTask.whenComplete(() {})).ref.getDownloadURL();
      return downloadUrl.toString();
    } catch (e, s) {
      debugPrint('apiManager.uploadPostVideoThumbnail $e $s');
      return 'no_thumbnail';
    }
  }

  @override
  publishPost({
    required String authorID,
    required List<MediaContainer> postMedia,
    required String postLocation,
    required String postText,
  }) async {
    List<Map<String, dynamic>> postMediaList = [];
    for (var media in postMedia) {
      postMediaList.add(media.toJson());
    }
    await functions.httpsCallable('addPost').call({
      'authorID': authorID,
      'postData': {
        'postMedia': postMediaList,
        'postText': postText,
        'location': postLocation,
      }
    });
  }

  @override
  publishStory(
      {required File storyFile,
      required String storyType,
      required String authorID}) async {
    var uniqueID = const Uuid().v4();
    String storagePath =
        'flutter/social_network/stories/$uniqueID.${storyType == 'image' ? 'png' : 'mp4'}';
    MediaContainer? storyMediaContainer;
    if (storyType == 'image') {
      storyMediaContainer = await uploadFeedImage(
        feedImage: storyFile,
        uploadProgress: '1 of 1'.tr(),
        storagePath: storagePath,
      );
    } else if (storyType == 'video') {
      storyMediaContainer = await uploadFeedVideo(
        feedVideo: storyFile,
        feedVideoThumbnail: null,
        uploadProgress: '1 of 1'.tr(),
        storagePath: storagePath,
      );
    }
    if (storyMediaContainer != null) {
      await functions.httpsCallable('addStory').call({
        'authorID': authorID,
        'storyData': {
          'storyMediaURL': storyMediaContainer.url,
          'storyType': storyMediaContainer.mime
        }
      });
    }
  }

  @override
  Future<List<InstagramPostModel>> fetchPosts(
      {required String userID, required int page, required int size}) async {
    HttpsCallableResult result = await functions
        .httpsCallable('listHomeFeedPosts')
        .call({'userID': userID, 'page': page, 'size': size});
    if (result.data['success']) {
      List<InstagramPostModel> postsList = [];
      for (var post in result.data['posts']) {
        try {
          InstagramPostModel instagramPostModel =
              InstagramPostModel.fromJson(Map<String, dynamic>.from(post));
          instagramPostModel.isLoved = instagramPostModel.isPostLoved(userID);
          if (instagramPostModel.postMedia.isNotEmpty) {
            postsList.add(instagramPostModel);
          }
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.fetchPosts $e $s}');
        }
      }
      return postsList;
    } else {
      return [];
    }
  }

  @override
  Future<List<StoryModel>> fetchStories(
      {required String currentUserID,
      required int page,
      required int size}) async {
    HttpsCallableResult result = await functions
        .httpsCallable('listStories')
        .call({'userID': currentUserID, 'page': page, 'size': size});
    if (result.data['success']) {
      List<StoryModel> storiesList = [];
      for (var post in result.data['stories']) {
        try {
          storiesList.add(StoryModel.fromJson(Map<String, dynamic>.from(post)));
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.fetchStories $e $s}');
        }
      }
      return storiesList;
    } else {
      return [];
    }
  }

  @override
  Stream<List<InstagramPostModel>> listenToPosts(
      {required String userID}) async* {
    StreamController<List<InstagramPostModel>> postsStream =
        StreamController<List<InstagramPostModel>>();
    var livePostsStreamSub = firestore
        .collection(socialFeedsCollection)
        .doc(userID)
        .collection(homePostsFeedLiveCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshots) async {
      List<InstagramPostModel> postsList = [];
      for (var post in snapshots.docs) {
        try {
          InstagramPostModel instagramPostModel =
              InstagramPostModel.fromJson(post.data());
          instagramPostModel.isLoved = instagramPostModel.isPostLoved(userID);
          if (instagramPostModel.postMedia.isNotEmpty) {
            postsList.add(instagramPostModel);
          }
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.listenToPosts $e, $s');
        }
      }
      postsStream.add(postsList);
    });
    feedStreamSubs.add(livePostsStreamSub);
    yield* postsStream.stream;
  }

  @override
  Stream<List<StoryModel>> listenToStories(
      {required String currentUserID}) async* {
    StreamController<List<StoryModel>> storiesStream =
        StreamController<List<StoryModel>>();
    int tsToMillis = Timestamp.now().millisecondsSinceEpoch;
    DateTime compareDate =
        DateTime.fromMillisecondsSinceEpoch(tsToMillis - (24 * 60 * 60 * 1000));
    DateTime dateUntil =
        DateTime.fromMillisecondsSinceEpoch(tsToMillis + (24 * 60 * 60 * 1000));

    var livePostsStreamSub = firestore
        .collection(socialFeedsCollection)
        .doc(currentUserID)
        .collection(storiesFeedLiveCollection)
        .where('createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromMillisecondsSinceEpoch(
                    compareDate.millisecondsSinceEpoch)
                .seconds)
        .where('createdAt',
            isLessThanOrEqualTo: Timestamp.fromMillisecondsSinceEpoch(
                    dateUntil.millisecondsSinceEpoch)
                .seconds)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshots) {
      List<StoryModel> storiesList = [];
      for (var story in snapshots.docs) {
        try {
          storiesList.add(StoryModel.fromJson(story.data()));
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.listenToStories $e, $s');
        }
      }
      storiesStream.add(storiesList);
    });
    feedStreamSubs.add(livePostsStreamSub);
    yield* storiesStream.stream;
  }

  @override
  cleanFeedStreams() async {
    for (var streamSub in feedStreamSubs) {
      await streamSub.cancel();
    }
    feedStreamSubs.clear();
  }

  Future<File> compressImage(File file) async {
    final dir = path.dirname(file.path);
    final targetPath = path.join(dir, 'compressed_${path.basename(file.path)}');

    final result = await FlutterImageCompress.compressAndGetFile(
      file.path,
      targetPath,
      quality: 25,
    );

    return File(result?.path ?? file.path);
  }

  Future<File> _compressVideo(File file) async {
    MediaInfo? info = await VideoCompress.compressVideo(file.path,
        quality: VideoQuality.DefaultQuality,
        deleteOrigin: false,
        includeAudio: true,
        frameRate: 24);
    if (info != null) {
      File compressedVideo = File(info.path!);
      return compressedVideo;
    } else {
      return file;
    }
  }

  @override
  deletePost({required String postID, required String authorID}) async =>
      await functions.httpsCallable('deletePost').call({
        'authorID': authorID,
        'postID': postID,
      });

  @override
  addReaction(
          {required String postID,
          required String reaction,
          required String authorID}) async =>
      functions.httpsCallable('addReaction').call({
        'authorID': authorID,
        'postID': postID,
        'reaction': reaction,
      });

  @override
  Future<List<InstagramPostModel>> fetchDiscoverFeedPosts({
    required String currentUserID,
    required int page,
    required int size,
  }) async {
    HttpsCallableResult result = await functions
        .httpsCallable('listDiscoverFeedPosts')
        .call({'userID': currentUserID, 'page': page, 'size': size});
    if (result.data['success']) {
      List<InstagramPostModel> postsList = [];
      for (var post in result.data['posts']) {
        try {
          InstagramPostModel instagramPostModel =
              InstagramPostModel.fromJson(Map<String, dynamic>.from(post));
          instagramPostModel.isLoved =
              instagramPostModel.isPostLoved(currentUserID);
          if (instagramPostModel.postMedia.isNotEmpty) {
            postsList.add(instagramPostModel);
          }
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.fetchDiscoverFeedPosts $e $s}');
        }
      }
      return postsList;
    } else {
      return [];
    }
  }

  @override
  Future<List<InstagramPostModel>> fetchProfileFeedPosts(
      {required String currentUserID,
      required String userID,
      required int page,
      required int size}) async {
    HttpsCallableResult result = await functions
        .httpsCallable('listProfileFeedPosts')
        .call({'userID': userID, 'page': page, 'size': size});
    if (result.data['success']) {
      List<InstagramPostModel> postsList = [];
      for (var post in result.data['posts']) {
        try {
          InstagramPostModel instagramPostModel =
              InstagramPostModel.fromJson(Map<String, dynamic>.from(post));
          instagramPostModel.isLoved =
              instagramPostModel.isPostLoved(currentUserID);
          if (instagramPostModel.postMedia.isNotEmpty) {
            postsList.add(instagramPostModel);
          }
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.fetchProfileFeedPosts $e $s}');
        }
      }
      return postsList;
    } else {
      return [];
    }
  }

  @override
  Stream<List<InstagramPostModel>> listenToProfileFeedPosts(
      {required String currentUserID, required String userID}) async* {
    StreamController<List<InstagramPostModel>> postsStream =
        StreamController<List<InstagramPostModel>>();
    var liveProfilePostsStreamSub = firestore
        .collection(socialFeedsCollection)
        .doc(userID)
        .collection(profileFeedLiveCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshots) async {
      List<InstagramPostModel> postsList = [];
      for (var post in snapshots.docs) {
        try {
          InstagramPostModel postModel =
              InstagramPostModel.fromJson(post.data());
          postModel.isLoved = postModel.isPostLoved(currentUserID);
          if (postModel.postMedia.isNotEmpty) {
            postsList.add(postModel);
          }
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.listenToProfileFeedPosts $e, $s');
        }
      }
      postsStream.add(postsList);
    });
    profileFeedStreamSubs.add(liveProfilePostsStreamSub);
    yield* postsStream.stream;
  }

  @override
  cleanProfileFeedStreams() async {
    for (var streamSub in profileFeedStreamSubs) {
      await streamSub.cancel();
    }
    profileFeedStreamSubs.clear();
  }
}
