part of 'home_feed_bloc.dart';

abstract class HomeFeedState {}

class HomeFeedInitial extends HomeFeedState {}

class NewStoriesPageState extends HomeFeedState {
  Map<String, List<StoryModel>> newPage;
  int oldPageKey;

  NewStoriesPageState({required this.newPage, required this.oldPageKey});
}

class UpdateLiveStoriesState extends HomeFeedState {
  Map<String, List<StoryModel>> liveStories;

  UpdateLiveStoriesState({required this.liveStories});
}

class StoriesPageErrorState extends HomeFeedState {
  dynamic error;

  StoriesPageErrorState({required this.error});
}

class NewPostsPageState extends HomeFeedState {
  List<InstagramPostModel> newPage;
  int oldPageKey;

  NewPostsPageState({required this.newPage, required this.oldPageKey});
}

class UpdateLivePostsState extends HomeFeedState {
  List<InstagramPostModel> livePosts;

  UpdateLivePostsState({required this.livePosts});
}

class PostsPageErrorState extends HomeFeedState {
  dynamic error;

  PostsPageErrorState({required this.error});
}

class PostDeletedState extends HomeFeedState {
  String postID;

  PostDeletedState({required this.postID});
}

class UserReportDoneState extends HomeFeedState {
  String message;
  String reportedUserID;

  UserReportDoneState(this.message, this.reportedUserID);
}

class BlockUserErrorState extends HomeFeedState {
  String errorMessage;

  BlockUserErrorState({required this.errorMessage});
}
