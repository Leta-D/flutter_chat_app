import 'package:instaflutter/core/model/social_comment_model.dart';
import 'package:instaflutter/constants.dart';

class CommentsDataFactory {
  List<SocialCommentModel> liveComments = [];
  List<SocialCommentModel> historicalComments = [];

  CommentsDataFactory({this.liveComments = const [], historicalComments})
      : historicalComments = historicalComments ?? [];

  set newLiveComments(List<SocialCommentModel> value) {
    if (value.length == liveCollectionLimit) {
      historicalComments.insertAll(0, liveComments);
      historicalComments.removeWhere((element) => value
          .where((liveElement) => liveElement.id == element.id)
          .isNotEmpty);
    }
    liveComments = value;
  }

  appendHistoricalComments(List<SocialCommentModel> value) {
    historicalComments.removeWhere((element) =>
        value.where((liveElement) => liveElement.id == element.id).isNotEmpty);
    historicalComments.addAll(value);
  }

  List<SocialCommentModel> getAllComments() =>
      [...liveComments + historicalComments];
}
