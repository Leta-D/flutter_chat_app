// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_google_places_hoc081098/google_maps_webservice_places.dart';
import 'package:http/http.dart' as http;
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/media_container.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_repository.dart';
import 'package:mime/mime.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:video_compress/video_compress.dart' show Compress, VideoCompress;


part 'create_post_event.dart';

part 'create_post_state.dart';

class CreatePostBloc extends Bloc<CreatePostEvent, CreatePostState> {
  final FeedRepository feedRepository;
  final InstagramUser currentUser;
  final List<File> postMedia;
  File? videoThumbnail;

  CreatePostBloc({
    required this.feedRepository,
    required this.currentUser,
    required this.postMedia,
  }) : super(CreatePostInitial()) {
    getNearbyLocations();
    bool isVideo =
        lookupMimeType(postMedia.first.path)?.contains('video') ?? false;
    if (isVideo) {
      generateVideoThumbnail();
    } else {
      emit(DisplayPostMediaThumbnailState(thumbnail: postMedia.first));
    }

    on<GetPlaceDetailsEvent>((event, emit) async {
      PlacesDetailsResponse placeData =
          await GoogleMapsPlaces(apiKey: googleApiKey)
              .getDetailsByPlaceId(event.placeID);
      emit(NewPlaceDetailsResponseState(placeData: placeData.result));
    });
    on<PublishPostEvent>((event, emit) async {
      List<MediaContainer> mediaFilesURLs = [];
      if (postMedia.isNotEmpty) {
        updateProgress('Uploading Post Media {} of {}'
            .tr(args: ['1', '${postMedia.length}']));
        for (int i = 0; i < postMedia.length; i++) {
          if (i != 0) {
            updateProgress('Uploading Post Media {} of {}'
                .tr(args: ['${i + 1}', '${postMedia.length}']));
          }
          if (lookupMimeType(postMedia[i].path)?.contains('image') ?? false) {
            MediaContainer imageContainer =
                await feedRepository.uploadFeedImage(
                    compress: false,
                    feedImage: postMedia[i],
                    uploadProgress: '{} of {}'
                        .tr(args: ['${i + 1}', '${postMedia.length}']));
            mediaFilesURLs.add(imageContainer);
          } else {
            //upload post video
            MediaContainer videoContainer =
                await feedRepository.uploadFeedVideo(
                    feedVideo: postMedia[i],
                    feedVideoThumbnail: videoThumbnail!,
                    uploadProgress: '{} of {}'
                        .tr(args: ['${i + 1}', '${postMedia.length}']));
            mediaFilesURLs.add(videoContainer);
          }
        }
      }
      updateProgress('Publishing post, almost done...'.tr());
      await feedRepository.publishPost(
        authorID: currentUser.userID,
        postMedia: mediaFilesURLs,
        postLocation: event.postLocation,
        postText: event.postText,
      );
      mediaFilesURLs.clear();
      emit(PostPublishedSuccessState());
    });
    on<PlaceSelectedEvent>((event, emit) =>
        emit(NewPlaceDetailsResponseState(placeData: event.place)));
  }

  generateVideoThumbnail() async {
    final thumbnailFile = await VideoCompress.getFileThumbnail(
      postMedia.first.path,
      quality: 50,
      position: -1,
    );

    videoThumbnail = thumbnailFile;
    emit(DisplayPostMediaThumbnailState(thumbnail: videoThumbnail));
  }

  getNearbyLocations() async {
    final permission = await Permission.location.request();
    if (permission.isGranted) {
      Position? myLocation = await getCurrentLocation();
      final String url = 'https://maps.googleapis'
          '.com/maps/api/place/nearbysearch/json?location=${myLocation?.latitude ?? 0.01},${myLocation?.longitude ?? 0.01}&radius=1500&key=$googleApiKey';
      var response = await http
          .get(Uri.parse(url), headers: {'Accept': 'application/json'});
      List data = json.decode(response.body)['results'];
      List<PlaceDetails> places = [];
      try {
        for (var f in data) {
          places.add(PlaceDetails.fromJson(f));
        }
      } catch (e) {
        debugPrint(
            '_CreatePostScreenState.getNearbyLocations empty location data');
      }
      emit(UpdatedPlacesList(places: places));
    }
  }
}
