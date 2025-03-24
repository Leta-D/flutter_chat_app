import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/ui/full_screen_image_viewer/full_screen_image_viewer.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/filtered_image_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/create_post_screen.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/filters/filtered_image.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/filters/filters.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/filters/filters_bloc.dart';

class NewPhotoFilters extends StatefulWidget {
  final InstagramUser currentUser;
  final List<File> images;

  const NewPhotoFilters(
      {super.key, required this.currentUser, required this.images});

  @override
  State<NewPhotoFilters> createState() => _NewPhotoFiltersState();
}

class _NewPhotoFiltersState extends State<NewPhotoFilters> {
  PageController controller = PageController(
    initialPage: 0,
    keepPage: true,
    viewportFraction: 0.8,
  );
  int pageIndex = 0;
  ColorFilter filter = noFilter;
  late List<GlobalObjectKey> keys;
  late List<ColorFilter> selectedFilters;

  @override
  void initState() {
    super.initState();
    keys =
        List.generate(widget.images.length, (index) => GlobalObjectKey(index));
    selectedFilters = List.generate(widget.images.length, (index) => noFilter);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FiltersBloc(postImages: widget.images.toList()),
      child: Builder(builder: (blocContext) {
        return BlocConsumer<FiltersBloc, FiltersState>(
          listener: (context, state) async {
            if (state is AppliedFilterState) {
              context.read<LoadingCubit>().hideLoading();
              push(
                  context,
                  CreatePostWrappingWidget(
                    currentUser: widget.currentUser,
                    postMedia: state.finalImageList,
                  ));
            }
          },
          buildWhen: (old, current) =>
              old != current && current is AppliedFilterState,
          builder: (context, state) => Scaffold(
            appBar: AppBar(
              actions: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GestureDetector(
                      onTap: () async {
                        context.read<LoadingCubit>().showLoading(
                              context,
                              'Applying Filters...'.tr(),
                              false,
                              const Color(colorPrimary),
                            );
                        if (!mounted) return;
                        blocContext
                            .read<FiltersBloc>()
                            .add(ApplyFiltersEvent());
                      },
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
            body: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: controller,
                    onPageChanged: (int index) => blocContext
                        .read<FiltersBloc>()
                        .add(ImageChangedEvent(index: index)),
                    itemCount: widget.images.length,
                    scrollDirection: Axis.horizontal,
                    itemBuilder: (context, index) => GestureDetector(
                      onTap: () => push(
                          context,
                          FullScreenImageViewer(
                            imageUrl: '',
                            imageFile: widget.images[index],
                          )),
                      child: FilteredImageWidget(
                        boundaryKey: keys[index],
                        filteredImage: FilteredImageModel(
                            imageFile: widget.images[index],
                            colorFilter: noFilter),
                        index: index,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.3,
                  child: BlocConsumer<FiltersBloc, FiltersState>(
                    listener: (context, state) {
                      if (state is ImageChangedState) {
                        pageIndex = state.index;
                      }
                    },
                    builder: (context, state) {
                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: namedFilters.entries.length,
                        itemBuilder: (BuildContext context, int index) =>
                            FilterItem(
                          boundaryKey: keys[pageIndex],
                          filter: namedFilters.entries.elementAt(index),
                          pageViewIndex: pageIndex,
                          filename: '',
                          image: widget.images[pageIndex],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
