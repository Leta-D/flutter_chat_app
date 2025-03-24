import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/instagram/ui/container/container_screen.dart';
import 'package:image_picker/image_picker.dart';

part 'container_event.dart';

part 'container_state.dart';

class ContainerBloc extends Bloc<ContainerEvent, ContainerState> {
  final ImagePicker _imagePicker = ImagePicker();

  ContainerBloc() : super(ContainerInitial()) {
    on<AddMediaToStoryEvent>((event, emit) async {
      XFile? mediaFile;
      ImageSource source =
          event.isGallerySource ? ImageSource.gallery : ImageSource.camera;
      if (event.isImage) {
        mediaFile = await _imagePicker.pickImage(source: source);
      } else {
        mediaFile = await _imagePicker.pickVideo(source: source);
      }

      if (mediaFile != null) {
        emit(MediaSelectedState(
          mediaFile: File(mediaFile.path),
          mediaType: event.isImage ? 'image' : 'video',
        ));
      }
    });
    on<TabSelectedEvent>((event, emit) => emit(TabSelectedState(
          currentTabIndex: event.currentTabIndex,
          currentWidget: event.currentWidget,
          drawerSelection: event.drawerSelection,
          appBarTitle: event.appBarTitle,
        )));
  }
}
