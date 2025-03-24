part of 'gallery_bloc.dart';

abstract class GalleryEvent {}

class FetchMediaPageEvent extends GalleryEvent {
  int page;
  int size;
  Completer<List<AssetEntity>>? completer;

  FetchMediaPageEvent({required this.page, required this.size, this.completer});
}

class RedrawEvent extends GalleryEvent {}

class PublishVideoEvent extends GalleryEvent {
  AssetEntity video;

  PublishVideoEvent({required this.video});
}

class PublishImagesEvent extends GalleryEvent {
  List<File> originalImages;

  PublishImagesEvent({required this.originalImages});
}
