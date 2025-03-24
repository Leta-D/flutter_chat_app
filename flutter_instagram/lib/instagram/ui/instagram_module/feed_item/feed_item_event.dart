part of 'feed_item_bloc.dart';

abstract class FeedItemEvent {}

class PostUpdatedEvent extends FeedItemEvent {
  InstagramPostModel instagramPostModel;

  PostUpdatedEvent({required this.instagramPostModel});
}
