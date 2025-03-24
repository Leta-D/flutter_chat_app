import 'dart:async';
import 'package:instaflutter/core/model/social_comment_model.dart';
import 'package:instaflutter/core/utils/social_comments/api/comments_repository.dart';

class CommentsCustomBackend extends CommentsRepository {
  @override
  addComment(
      {required String postID,
      required String authorID,
      required String commentText}) {
    // TODO: implement addComment
    throw UnimplementedError();
  }

  @override
  cleanCommentsStreams() {
    // TODO: implement cleanCommentsStreams
    throw UnimplementedError();
  }

  @override
  Future<List<SocialCommentModel>> fetchComments(
      {required String postID, required int page, required int size}) {
    // TODO: implement fetchComments
    throw UnimplementedError();
  }

  @override
  Stream<List<SocialCommentModel>> listenToComments({required String postID}) {
    // TODO: implement listenToComments
    throw UnimplementedError();
  }
}
