import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/create_post_screen.dart';

class RecordVideoScreen extends StatefulWidget {
  final InstagramUser currentUser;

  const RecordVideoScreen({super.key, required this.currentUser});

  @override
  State<RecordVideoScreen> createState() => _RecordVideoScreenState();
}

class _RecordVideoScreenState extends State<RecordVideoScreen> {
  XFile? video;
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
        'Record Video'.tr(),
        'Record a video to share with your friends.'.tr(),
        buttonTitle: 'Open Camera'.tr(),
        isDarkMode: isDarkMode(context),
        action: () => recordVideo(),
        colorPrimary: const Color(colorPrimary),
      ),
    );
  }

  void recordVideo() async {
    if (mounted) {
      try {
        video = await _imagePicker.pickVideo(source: ImageSource.camera);
        if (video != null) {
          if (!mounted) return;
          push(
            context,
            CreatePostWrappingWidget(
                currentUser: widget.currentUser,
                postMedia: [File(video!.path)]),
          );
        }
      }
      catch(e){
        print(e.toString());
      }
    }
  }

  initScreenState() async =>
      await Future.delayed(const Duration(seconds: 1), () {
        recordVideo();
      });
}
