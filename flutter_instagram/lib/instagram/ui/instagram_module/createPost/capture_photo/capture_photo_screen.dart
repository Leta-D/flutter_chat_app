import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_api_manager.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/filters/new_photo_filters.dart';

class CapturePhotoScreen extends StatefulWidget {
  final InstagramUser currentUser;

  const CapturePhotoScreen({super.key, required this.currentUser});

  @override
  State<CapturePhotoScreen> createState() => _CapturePhotoScreenState();
}

class _CapturePhotoScreenState extends State<CapturePhotoScreen> {
  XFile? image;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    initScreenState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      : Colors.grey.shade900),
            ),
          ),
        ),
      ),
      body: showEmptyState(
        'Capture Image'.tr(),
        'Capture an image to share with your friends.'.tr(),
        buttonTitle: 'Open Camera'.tr(),
        isDarkMode: isDarkMode(context),
        action: () => captureImageFromCamera(),
        colorPrimary: const Color(colorPrimary),
      ),
    );
  }

  void captureImageFromCamera() async {
    if (mounted) {
      image = await _imagePicker.pickImage(source: ImageSource.camera);
      if (image != null) {
        if (!mounted) return;
         context.read<LoadingCubit>().showLoading(
              context,
              'Preparing images...'.tr(),
              false,
              const Color(colorPrimary),
            );
        File compressedImage =
            await feedApiManager.compressImage(File(image!.path));
        if (!mounted) return;
        context.read<LoadingCubit>().hideLoading();
        if (!mounted) return;
        push(
          context,
          NewPhotoFilters(
            currentUser: widget.currentUser,
            images: [compressedImage],
          ),
        );
      }
    }
  }

  initScreenState() async =>
      await Future.delayed(const Duration(seconds: 1), () {
        captureImageFromCamera();
      });
}
