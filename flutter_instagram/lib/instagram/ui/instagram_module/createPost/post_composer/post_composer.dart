import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/capture_photo/capture_photo_screen.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/gallery/gallery_screen.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/record_video/record_video_screen.dart';

class PostComposer extends StatelessWidget {
  final InstagramUser currentUser;

  const PostComposer({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        bottomNavigationBar: SafeArea(
          child: TabBar(
            labelColor: isDarkMode(context)
                ? Colors.grey.shade50
                : Colors.grey.shade900,
            unselectedLabelColor: Colors.grey,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'Library'.tr()),
              Tab(text: 'Photo'.tr()),
              Tab(text: 'Video'.tr()),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            physics: const NeverScrollableScrollPhysics(),
            children: [
              GalleryWrappingWidget(currentUser: currentUser),
              CapturePhotoScreen(currentUser: currentUser),
              RecordVideoScreen(currentUser: currentUser),
            ],
          ),
        ),
      ),
    );
  }
}
