part of 'create_post_bloc.dart';

abstract class CreatePostState {}

class CreatePostInitial extends CreatePostState {}

class NewPlaceDetailsResponseState extends CreatePostState {
  PlaceDetails placeData;

  NewPlaceDetailsResponseState({required this.placeData});
}

class UpdatedPlacesList extends CreatePostState {
  List<PlaceDetails> places;

  UpdatedPlacesList({required this.places});
}

class DisplayPostMediaThumbnailState extends CreatePostState {
  File? thumbnail;

  DisplayPostMediaThumbnailState({required this.thumbnail});
}

class PostPublishedSuccessState extends CreatePostState {}
