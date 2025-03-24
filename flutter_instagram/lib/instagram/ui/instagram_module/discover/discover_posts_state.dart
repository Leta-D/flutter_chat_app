part of 'discover_posts_bloc.dart';

abstract class DiscoverPostsState {}

class DiscoverPostsInitial extends DiscoverPostsState {}

class PageErrorState extends DiscoverPostsState {
  dynamic error;

  PageErrorState({required this.error});
}

class NewFeedState extends DiscoverPostsState {
  List<InstagramPostModel> posts;
  int oldPageKey;

  NewFeedState({required this.posts, required this.oldPageKey});
}
