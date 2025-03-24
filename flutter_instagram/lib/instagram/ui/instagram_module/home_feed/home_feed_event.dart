part of 'home_feed_bloc.dart';

abstract class HomeFeedEvent {}

class FetchStoriesPageEvent extends HomeFeedEvent {
  int page;
  int size;

  FetchStoriesPageEvent({required this.page, required this.size});
}

class FetchPostsPageEvent extends HomeFeedEvent {
  int page;
  int size;

  FetchPostsPageEvent({required this.page, required this.size});
}

class DeletePostEvent extends HomeFeedEvent {
  String postID;

  DeletePostEvent({required this.postID});
}

class AddPostReactionEvent extends HomeFeedEvent {
  String postID;
  String reaction;

  AddPostReactionEvent({required this.postID, required this.reaction});
}

class BlockUserEvent extends HomeFeedEvent {
  User targetUser;
  String action;

  BlockUserEvent({
    required this.targetUser,
    required this.action,
  });
}
