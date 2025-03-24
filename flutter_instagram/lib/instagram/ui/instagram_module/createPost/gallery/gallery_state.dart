part of 'gallery_bloc.dart';

abstract class GalleryState {}

class GalleryInitial extends GalleryState {}

class NewMediaPageState extends GalleryState {
  List<AssetEntity> newMediaPage;
  int oldKey;

  NewMediaPageState({required this.newMediaPage, required this.oldKey});
}

class PermissionNotGrantedState extends GalleryState {}

class RedrawState extends GalleryState {}

class PublishMediaState extends GalleryState {
  List<File> mediaFiles;

  PublishMediaState({required this.mediaFiles});
}

class ErrorState extends GalleryState {
  String message;

  ErrorState({required this.message});
}
