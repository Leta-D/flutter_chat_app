import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_google_places_hoc081098/flutter_google_places_hoc081098.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:flutter_google_places_hoc081098/google_maps_webservice_places.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_api_manager.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/create_post_bloc.dart';
import 'package:video_compress/video_compress.dart';

class CreatePostWrappingWidget extends StatelessWidget {
  final InstagramUser currentUser;
  final List<File> postMedia;

  const CreatePostWrappingWidget({
    super.key,
    required this.currentUser,
    required this.postMedia,
  });

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => CreatePostBloc(
      postMedia: postMedia,
      currentUser: currentUser,
      feedRepository: feedApiManager,
    ),
    child: CreatePostScreen(currentUser: currentUser, postMedia: postMedia),
  );
}

class CreatePostScreen extends StatefulWidget {
  final InstagramUser currentUser;
  final List<File> postMedia;

  const CreatePostScreen({
    super.key,
    required this.currentUser,
    required this.postMedia,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  late InstagramUser currentUser;
  String _userLocation = '';
  bool isVideo = false;
  final TextEditingController _postController = TextEditingController();
  List<PlaceDetails> places = [];
  File? thumbnailFile;

  @override
  void initState() {
    super.initState();
    currentUser = widget.currentUser;
    _determineMediaType();
  }

  void _determineMediaType() {
    if (widget.postMedia.isNotEmpty) {
      String extension = widget.postMedia.first.path
          .split('.')
          .last
          .toLowerCase();
      isVideo = ['mp4', 'mov', 'avi', 'wmv', 'flv', 'webm'].contains(extension);
      if (isVideo) {
        isVideo = true;
        _generateVideoThumbnail();
      }
    } else {
      isVideo = false;
    }
  }

  Future<void> _generateVideoThumbnail() async {
    try {
      final thumbnail = await VideoCompress.getFileThumbnail(
        widget.postMedia.first.path,
        quality: 50,
        position: -1,
      );

      setState(() {
        thumbnailFile = thumbnail;
      });
    } catch (e) {
      print('Error generating thumbnail: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CreatePostBloc, CreatePostState>(
      listener: (innerContext, state) {
        if (state is PostPublishedSuccessState) {
          context.read<LoadingCubit>().hideLoading();
          _postController.clear();
          Navigator.of(
            context,
          ).popUntil((Route<dynamic> route) => route.isFirst);
          showSnackBar(context, 'Post has been published successfully'.tr());
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: Center(
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Text(
                'Cancel'.tr(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode(context)
                      ? Colors.grey.shade50
                      : Colors.grey.shade900,
                ),
              ),
            ),
          ),
          title: const Text('New post').tr(),
          actions: [
            GestureDetector(
              onTap: () {
                context.read<LoadingCubit>().showLoading(
                  context,
                  'Publishing post...'.tr(),
                  false,
                  const Color(colorPrimary),
                );
                context.read<CreatePostBloc>().add(
                  PublishPostEvent(
                    postLocation: _userLocation,
                    postText: _postController.text.trim(),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Text(
                    'Share',
                    style: TextStyle(
                      color: isDarkMode(context)
                          ? Colors.grey.shade50
                          : Colors.grey.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ).tr(),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(height: 0),
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    isVideo
                        ? thumbnailFile != null
                              ? Image.file(
                                  thumbnailFile!,
                                  width: 110,
                                  height: 110,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 110,
                                  height: 110,
                                  color: Colors.grey,
                                  child: const Icon(Icons.video_library),
                                )
                        : Image.file(
                            widget.postMedia.first,
                            width: 110,
                            height: 110,
                            fit: BoxFit.cover,
                          ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        keyboardType: TextInputType.multiline,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        controller: _postController,
                        decoration: InputDecoration(
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide.none,
                          ),
                          hintText: 'What\'s on your mind, {} ?'.tr(
                            args: [currentUser.firstName],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 0),
              ListTile(
                title: const Text('Add Location'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                trailing: const Icon(CupertinoIcons.forward),
                onTap: () async {
                  Prediction? p = await PlacesAutocomplete.show(
                    context: context,
                    apiKey: googleApiKey,
                    mode: Mode.fullscreen,
                    language: EasyLocalization.of(context)?.locale.languageCode,
                  );
                  if (p != null) {
                    if (!mounted) return;
                    context.read<CreatePostBloc>().add(
                      GetPlaceDetailsEvent(placeID: p.placeId ?? ''),
                    );
                  }
                },
              ),
              BlocConsumer<CreatePostBloc, CreatePostState>(
                listener: (context, state) {
                  if (state is NewPlaceDetailsResponseState) {
                    _userLocation = state.placeData.name;
                    if (!places.contains(state.placeData)) {
                      places.insert(0, state.placeData);
                    }
                  } else if (state is UpdatedPlacesList) {
                    places = state.places;
                  }
                },
                builder: (context, state) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Wrap(
                    children: places
                        .getRange(0, places.length >= 3 ? 3 : places.length)
                        .map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(left: 0, right: 8),
                            child: ChoiceChip(
                              selected: _userLocation == e.name,
                              onSelected: (value) => context
                                  .read<CreatePostBloc>()
                                  .add(PlaceSelectedEvent(place: e)),
                              selectedColor: const Color(colorPrimary),
                              label: Text(
                                e.name,
                                style: TextStyle(
                                  color: _userLocation == e.name
                                      ? isDarkMode(context)
                                            ? Colors.grey.shade900
                                            : Colors.grey.shade50
                                      : null,
                                ),
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList()
                        .cast<Widget>(),
                  ),
                ),
              ),
              const Divider(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _postController.dispose();
    super.dispose();
  }
}
