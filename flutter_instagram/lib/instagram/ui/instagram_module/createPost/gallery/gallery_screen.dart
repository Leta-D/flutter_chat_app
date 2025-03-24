import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/create_post_screen.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/filters/new_photo_filters.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/gallery/gallery_bloc.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

import 'package:transparent_image/transparent_image.dart';

class GalleryWrappingWidget extends StatelessWidget {
  final InstagramUser currentUser;

  const GalleryWrappingWidget({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GalleryBloc(),
      child: GalleryScreen(currentUser: currentUser),
    );
  }
}

class GalleryScreen extends StatefulWidget {
  final InstagramUser currentUser;

  const GalleryScreen({super.key, required this.currentUser});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  AssetEntity? bigPhotoMedia;
  List<String> selectedMediaIDs = [];
  bool alreadyPickedVideo = false;
  late final PagingController<int, AssetEntity> mediaController;
  // PagingController<int, AssetEntity> mediaController =
  //     PagingController(firstPageKey: 0, invisibleItemsThreshold: 10);

  int pageSize = 30;

  @override
  void initState() {
    super.initState();
    mediaController = PagingController<int, AssetEntity>(
      fetchPage: (pageKey) {
        final completer = Completer<List<AssetEntity>>();

        context.read<GalleryBloc>().add(FetchMediaPageEvent(
            page: pageKey, size: pageSize, completer: completer));

        return completer.future;
      },
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
    );

    // mediaController.addPageRequestListener((pageKey) {
    //   context
    //       .read<GalleryBloc>()
    //       .add(FetchMediaPageEvent(page: pageKey, size: pageSize));
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          BlocBuilder<GalleryBloc, GalleryState>(
            builder: (context, state) => Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Visibility(
                  visible: selectedMediaIDs.isNotEmpty,
                  child: GestureDetector(
                    onTap: () => onNextClick(),
                    child: Text(
                      'Next'.tr(),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDarkMode(context)
                              ? Colors.grey.shade50
                              : Colors.grey.shade900),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        leading: Center(
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Text(
              'Cancel'.tr(),
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDarkMode(context)
                      ? Colors.grey.shade50
                      : Colors.grey.shade900),
            ),
          ),
        ),
      ),
      body: BlocConsumer<GalleryBloc, GalleryState>(
        listener: (context, state) {
          if (state is NewMediaPageState) {
            if (state.oldKey == 0) {
              bigPhotoMedia = state.newMediaPage.isNotEmpty
                  ? state.newMediaPage.first
                  : null;
            }
            final isLastPage = state.newMediaPage.length <= pageSize;

            final oldState = mediaController.value;
            final existing = oldState.items ?? <AssetEntity>[];

            final newPages = List<List<AssetEntity>>.from(oldState.pages ?? []);
            final newKeys = List<int>.from(oldState.keys ?? []);

            final newPageFiltered = state.newMediaPage
                .where((m) => !existing.any((e) => e.id == m.id))
                .toList();

            if (newPageFiltered.isNotEmpty) {
              newPages.add(newPageFiltered);
              newKeys.add(state.oldKey + 1);
            } else {
              newKeys.add(state.oldKey + 1);
            }

            mediaController.value = oldState.copyWith(
              pages: newPages,
              keys: newKeys,
              hasNextPage: !isLastPage,
              isLoading: false,
              error: null,
            );
            // if (isLastPage) {
            //   mediaController.appendLastPage(state.newMediaPage);
            // } else {
            //   mediaController.appendPage(state.newMediaPage, state.oldKey + 1);
            // }
          } else if (state is PublishMediaState) {
            context.read<LoadingCubit>().hideLoading();
            selectedMediaIDs.clear();
            // bigPhotoMedia = mediaController.itemList!.first;
            bigPhotoMedia = mediaController.value.items?.first;

            if (alreadyPickedVideo) {
              push(
                  context,
                  CreatePostWrappingWidget(
                    postMedia: state.mediaFiles,
                    currentUser: widget.currentUser,
                  ));
            } else {
              push(
                  context,
                  NewPhotoFilters(
                      images: state.mediaFiles,
                      currentUser: widget.currentUser));
            }
            alreadyPickedVideo = false;
          } else if (state is ErrorState) {
            showSnackBar(context, state.message);
          }
        },
        builder: (context, state) {
          if (state is PermissionNotGrantedState) {
            return showEmptyState(
              'Permission required'.tr(),
              'Photos and storage permissions are required to access media files.'
                  .tr(),
              isDarkMode: isDarkMode(context),
              buttonTitle: 'Request Permission'.tr(),
              action: () => context
                  .read<GalleryBloc>()
                  .add(FetchMediaPageEvent(page: 0, size: pageSize)),
              colorPrimary: const Color(colorPrimary),
            );
          } else {
            return Column(
              children: [
                bigPhotoMedia != null
                    ? SizedBox(
                        height: MediaQuery.of(context).size.height * 0.45,
                        child: FadeInImage(
                            fit: BoxFit.cover,
                            height: MediaQuery.of(context).size.height * 0.45,
                            width: MediaQuery.of(context).size.width,
                            placeholder: MemoryImage(kTransparentImage),
                            image: AssetEntityImageProvider(bigPhotoMedia!)),
                      )
                    : const SizedBox(),
                const SizedBox(height: 4),
                Expanded(
                  child: PagingListener(
                    controller: mediaController,
                    builder: (context, state, fetchNextPage) => PagedGridView(
                      state: state,
                      fetchNextPage: fetchNextPage,
                      builderDelegate: PagedChildBuilderDelegate<AssetEntity>(
                        animateTransitions: true,
                        invisibleItemsThreshold: 10,
                        noItemsFoundIndicatorBuilder: (context) => Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32.0, vertical: 32),
                          child: Center(
                            child: showEmptyState('No Media Found'.tr(),
                                'Your gallery is empty.'.tr()),
                          ),
                        ),
                        firstPageProgressIndicatorBuilder: (context) =>
                            const Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                        itemBuilder: (context, media, index) => GestureDetector(
                            child: Stack(
                              alignment: Alignment.topRight,
                              children: [
                                Positioned.fill(
                                  child: FadeInImage(
                                    fit: BoxFit.cover,
                                    placeholder: MemoryImage(kTransparentImage),
                                    image: AssetEntityImageProvider(
                                      media,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Container(
                                    height: 24,
                                    width: 24,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: selectedMediaIDs.contains(media.id)
                                          ? const Color(colorPrimary)
                                          : isDarkMode(context)
                                              ? Colors.black.withOpacity(.4)
                                              : Colors.white.withOpacity(.4),
                                      border: Border.all(
                                          color: isDarkMode(context)
                                              ? Colors.black
                                              : Colors.white),
                                    ),
                                    child: selectedMediaIDs.contains(media.id)
                                        ? Center(
                                            child: Text(
                                              '${selectedMediaIDs.indexOf(media.id) + 1}',
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          )
                                        : const Text(''),
                                  ),
                                ),
                                if (media.type == AssetType.video)
                                  Center(
                                    child: Icon(
                                      CupertinoIcons
                                          .arrowtriangle_right_circle_fill,
                                      size: 30,
                                      color: isDarkMode(context)
                                          ? Colors.grey.shade800
                                          : Colors.grey.shade200,
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () => onMediaClick(index)),
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              crossAxisSpacing: 4,
                              mainAxisSpacing: 4),
                    ),
                  ),
                ),
              ],
            );
          }

          // buildBody(layoutState);
        },
      ),
    );
  }

  onMediaClick(int index) async {
    if (mediaController.value.items![index].type == AssetType.image) {
      if (alreadyPickedVideo) {
        selectedMediaIDs.clear();
        alreadyPickedVideo = false;
        showSnackBar(
            context, 'Can\'t upload images with videos in the same post.');
      }
      if (selectedMediaIDs.contains(mediaController.value.items![index].id)) {
        selectedMediaIDs.remove(mediaController.value.items![index].id);
      } else {
        if (selectedMediaIDs.length < 10) {
          selectedMediaIDs.add(mediaController.value.items![index].id);
        } else {
          showSnackBar(context, 'Maximum number of selected images reached.');
        }
      }
    } else {
      alreadyPickedVideo = true;
      if (selectedMediaIDs.isNotEmpty) {
        showSnackBar(context,
            'Can\'t upload images with videos, or have multiple videos in the same post.');
      }
      selectedMediaIDs.clear();
      selectedMediaIDs.add(mediaController.value.items![index].id);
    }
    bigPhotoMedia = mediaController.value.items![index];
    context.read<GalleryBloc>().add(RedrawEvent());
  }

  onNextClick() async {
    context.read<LoadingCubit>().showLoading(
          context,
          alreadyPickedVideo
              ? 'Preparing video...'.tr()
              : 'Preparing images...'.tr(),
          false,
          const Color(colorPrimary),
        );
    if (alreadyPickedVideo) {
      if (!mounted) return;
      context.read<GalleryBloc>().add(PublishVideoEvent(
            video: mediaController.value.items!
                .where((element) => element.id == selectedMediaIDs.first)
                .first,
          ));
    } else {
      List<File> selectedFiles = [];
      await Future.forEach(selectedMediaIDs, (String id) async {
        selectedFiles.add((await mediaController.value.items!
            .where((element) => element.id == id)
            .first
            .file)!);
      });
      if (!mounted) return;
      context.read<GalleryBloc>().add(PublishImagesEvent(
            originalImages: selectedFiles,
          ));
    }
  }

  @override
  void dispose() {
    mediaController.dispose();
    super.dispose();
  }
}
