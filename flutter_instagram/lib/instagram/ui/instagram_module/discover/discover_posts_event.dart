part of 'discover_posts_bloc.dart';

abstract class DiscoverPostsEvent {}

class FetchDiscoverFeedPosts extends DiscoverPostsEvent {
  int page;
  int size;
  Completer<List<InstagramPostModel>>? completer;

  FetchDiscoverFeedPosts(
      {required this.page, required this.size, this.completer});
}
