import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/constants.dart';

class PostsDataFactory {
  List<InstagramPostModel> livePosts = [];
  List<InstagramPostModel> historicalPosts = [];

  PostsDataFactory({this.livePosts = const [], historicalPosts})
      : historicalPosts = historicalPosts ?? [];

  set newLivePosts(List<InstagramPostModel> value) {
    if (value.length == liveCollectionLimit) {
      historicalPosts.insertAll(0, livePosts);
      historicalPosts.removeWhere((element) => value
          .where((liveElement) => liveElement.id == element.id)
          .isNotEmpty);
    }
    livePosts = value;
  }

  appendHistoricalPosts(List<InstagramPostModel> value) {
    historicalPosts.removeWhere((element) =>
        value.where((liveElement) => liveElement.id == element.id).isNotEmpty);
    historicalPosts.addAll(value);
  }

  List<InstagramPostModel> getAllPosts() => [...livePosts + historicalPosts];
}
