import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/social_comment_model.dart';
import 'package:instaflutter/core/utils/social_comments/api/comments_repository.dart';

class CommentsFireStoreUtils extends CommentsRepository {
  List<StreamSubscription> commentStreamSubs = [];
  FirebaseFunctions functions = FirebaseFunctions.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  addComment(
          {required String postID,
          required String authorID,
          required String commentText}) async =>
      await functions.httpsCallable('addComment').call({
        'authorID': authorID,
        'postID': postID,
        'commentText': commentText,
      });

  @override
  Future<List<SocialCommentModel>> fetchComments(
      {required String postID, required int page, required int size}) async {
    HttpsCallableResult result = await functions
        .httpsCallable('listComments')
        .call({'postID': postID, 'page': page, 'size': size});
    if (result.data['success']) {
      List<SocialCommentModel> commentsList = [];
      for (var comment in result.data['comments']) {
        try {
          SocialCommentModel commentModel =
              SocialCommentModel.fromJson(Map<String, dynamic>.from(comment));
          commentsList.add(commentModel);
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.fetchComments $e $s}');
        }
      }
      return commentsList;
    } else {
      return [];
    }
  }

  @override
  Stream<List<SocialCommentModel>> listenToComments(
      {required String postID}) async* {
    StreamController<List<SocialCommentModel>> commentsStream =
        StreamController<List<SocialCommentModel>>();
    var liveCommentsStreamSub = firestore
        .collection(postsCollection)
        .doc(postID)
        .collection(commentsLiveCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshots) async {
      List<SocialCommentModel> commentsList = [];
      for (var comment in snapshots.docs) {
        try {
          SocialCommentModel commentModel =
              SocialCommentModel.fromJson(comment.data());
          commentsList.add(commentModel);
        } catch (e, s) {
          debugPrint('FeedFirebaseUtils.listenToComments $e, $s');
        }
      }
      commentsStream.add(commentsList);
    });
    commentStreamSubs.add(liveCommentsStreamSub);
    yield* commentsStream.stream;
  }

  @override
  cleanCommentsStreams() async {
    for (var streamSub in commentStreamSubs) {
      await streamSub.cancel();
    }
    commentStreamSubs.clear();
  }
}
