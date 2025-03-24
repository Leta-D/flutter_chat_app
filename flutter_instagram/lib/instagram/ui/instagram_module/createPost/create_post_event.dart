part of 'create_post_bloc.dart';

abstract class CreatePostEvent {}

class PublishPostEvent extends CreatePostEvent {
  String postText;
  String postLocation;

  PublishPostEvent({
    required this.postText,
    required this.postLocation,
  });
}

class GetPlaceDetailsEvent extends CreatePostEvent {
  String placeID;

  GetPlaceDetailsEvent({required this.placeID});
}

class PlaceSelectedEvent extends CreatePostEvent {
  PlaceDetails place;

  PlaceSelectedEvent({required this.place});
}
