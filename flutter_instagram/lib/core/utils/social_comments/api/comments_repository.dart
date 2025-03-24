import 'package:instaflutter/core/model/social_comment_model.dart';

abstract class CommentsRepository {
  addComment(
      {required String postID,
      required String authorID,
      required String commentText});

  Stream<List<SocialCommentModel>> listenToComments({required String postID});

  Future<List<SocialCommentModel>> fetchComments({
    required String postID,
    required int page,
    required int size,
  });

  cleanCommentsStreams();
}
