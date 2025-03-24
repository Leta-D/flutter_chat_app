import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'filters_event.dart';

part 'filters_state.dart';

class FiltersBloc extends Bloc<FiltersEvent, FiltersState> {
  List<File> postImages;

  FiltersBloc({required this.postImages}) : super(FiltersInitial()) {
    on<ImageChangedEvent>(
        (event, emit) => emit(ImageChangedState(index: event.index)));

    on<FilterSelectedEvent>((event, emit) async {
      emit(FilterSelectedState(
          filter: event.filter, imageIndex: event.imageIndex));
      await Future.delayed(const Duration(seconds: 1), () async {
        File newFilteredImage = await convertWidgetToImage(event.boundaryKey);
        postImages.removeAt(event.imageIndex);
        postImages.insert(event.imageIndex, newFilteredImage);
      });
    });

    on<ApplyFiltersEvent>(
        (event, emit) => emit(AppliedFilterState(finalImageList: postImages)));
  }

  Future<dynamic> convertWidgetToImage(GlobalKey key) async {
    try {
      RenderRepaintBoundary repaintBoundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary;
      ui.Image boxImage = await repaintBoundary.toImage(pixelRatio: 1);
      ByteData? byteData =
          await boxImage.toByteData(format: ui.ImageByteFormat.png);
      Uint8List? uint8list = byteData?.buffer.asUint8List();
      final directory = await getApplicationDocumentsDirectory();
      File imageFile =
          File('${directory.path}/filtered_image_${const Uuid().v4()}.jpg');
      await imageFile.writeAsBytes(uint8list!);
      return imageFile;
    } catch (e, s) {
      debugPrint('FiltersBloc.convertWidgetToImage $e $s}');
    }
  }
}
