part of 'feed_item_bloc.dart';

abstract class FeedItemState {}

class FeedItemInitial extends FeedItemState {}

class PostUpdatedState extends FeedItemState {
  InstagramPostModel instagramPostModel;

  PostUpdatedState({required this.instagramPostModel});
}
