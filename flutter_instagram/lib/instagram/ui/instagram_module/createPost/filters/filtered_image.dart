import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/instagram/model/filtered_image_model.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/filters/filters_bloc.dart';

class FilteredImageWidget extends StatelessWidget {
  final int index;
  final FilteredImageModel filteredImage;
  final GlobalKey boundaryKey;

  const FilteredImageWidget({
    super.key,
    required this.index,
    required this.filteredImage,
    required this.boundaryKey,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<FiltersBloc, FiltersState>(
      listener: (context, state) {
        if (state is FilterSelectedState) {
          if (state.imageIndex == index) {
            filteredImage.colorFilter = state.filter;
          }
        }
      },
      builder: (context, state) => Card(
        color: Colors.transparent,
        elevation: 16,
        shadowColor: Colors.grey,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
        child: RepaintBoundary(
          key: boundaryKey,
          child: ColorFiltered(
            colorFilter: filteredImage.colorFilter,
            child: Image.file(filteredImage.imageFile, fit: BoxFit.cover),
          ),
        ),
      ),
    );
  }
}

class FilterItem extends StatelessWidget {
  final MapEntry<String, ColorFilter> filter;
  final File image;
  final String filename;
  final int pageViewIndex;
  final GlobalKey boundaryKey;

  const FilterItem({
    super.key,
    required this.filter,
    required this.image,
    required this.filename,
    required this.pageViewIndex,
    required this.boundaryKey,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.read<FiltersBloc>().add(
        FilterSelectedEvent(
          filter: filter.value,
          imageIndex: pageViewIndex,
          boundaryKey: boundaryKey,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(3.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(filter.key, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 5.0),
            FilterThumbnailWidget(filter: filter.value, image: image),
          ],
        ),
      ),
    );
  }
}

class FilterThumbnailWidget extends StatelessWidget {
  const FilterThumbnailWidget({
    super.key,
    required this.image,
    required this.filter,
  });
  final ColorFilter filter;
  final File image;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(3.0),
      child: ColorFiltered(
        colorFilter: filter,
        child: Image.file(
          image,
          height: MediaQuery.of(context).size.height * 0.15,
          width: MediaQuery.of(context).size.width * 0.3,
          colorBlendMode: BlendMode.hardLight,
        ),
      ),
    );
  }
}
