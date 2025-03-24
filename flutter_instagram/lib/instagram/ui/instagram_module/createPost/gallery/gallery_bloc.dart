import 'dart:async';
import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

part 'gallery_event.dart';

part 'gallery_state.dart';

class GalleryBloc extends Bloc<GalleryEvent, GalleryState> {
  bool permissionGranted = false;
  List? collections;

  GalleryBloc() : super(GalleryInitial()) {
    on<FetchMediaPageEvent>((event, emit) async {
      if (event.page == 0) {
        final PermissionState ps = await PhotoManager.requestPermissionExtend();
        if (ps != PermissionState.authorized && ps != PermissionState.limited) {
          emit(PermissionNotGrantedState());
          return;
        }

        collections = await PhotoManager.getAssetPathList(
          type: RequestType.common,
        );
      }

      try {
        List<AssetEntity>? mediaPage =
            await getMediaPage(event.page, event.size);
        emit(NewMediaPageState(newMediaPage: mediaPage, oldKey: event.page));
      } catch (e) {
        emit(ErrorState(message: 'Error fetching media: ${e.toString()}'.tr()));
      }
    });

    on<RedrawEvent>((event, emit) => emit(RedrawState()));
    on<PublishVideoEvent>((event, emit) async {
      File? videoFile = await event.video.file;
      if (videoFile != null) {
        emit(PublishMediaState(mediaFiles: [videoFile]));
      } else {
        emit(ErrorState(message: 'Couldn\'t fetch video.'.tr()));
      }
    });
    on<PublishImagesEvent>((event, emit) =>
        emit(PublishMediaState(mediaFiles: event.originalImages)));

    // on<PublishMediaEvent>((event, emit) async {
    //   try {
    //     List<File> mediaFiles = [];
    //
    //     for (String mediaId in event.selectedMedia) {
    //       AssetEntity? media = await AssetEntity.fromId(mediaId);
    //       if (media != null) {
    //         File? file = await media.file;
    //         if (file != null) {
    //           mediaFiles.add(file);
    //         }
    //       }
    //     }
    //
    //     emit(PublishMediaState(mediaFiles: mediaFiles));
    //   } catch (e) {
    //     emit(ErrorState(message: 'Error publishing media.'.tr()));
    //   }
    // });
  }

  Future<bool> isPermissionGranted() async =>
      await Permission.storage.request().isGranted &&
      (await Permission.photos.status.isGranted ||
          await Permission.photos.request().isGranted);

  Future<List<AssetEntity>> getMediaPage(int page, int size) async {
    final List<AssetEntity> mediaPage =
        await collections![0].getAssetListPaged(page: page, size: size);
    return mediaPage
      ..sort((x, y) => y.createDateTime.compareTo(x.createDateTime));
  }
}
