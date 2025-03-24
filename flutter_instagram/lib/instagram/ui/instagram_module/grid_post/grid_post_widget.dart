import 'package:flutter/cupertino.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/ui/instagram_module/detailed_post/detailed_post_screen.dart';

class GridPostWidget extends StatelessWidget {
  final InstagramPostModel post;
  final int index;
  final InstagramUser currentUser;

  const GridPostWidget(
      {super.key,
      required this.post,
      required this.index,
      required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: ObjectKey(index),
      onTap: () {
        push(
            context,
            DetailedPostScreen(
              post: post,
              currentUser: currentUser,
            ));
      },
      child: post.postMedia.first.mime.contains('image')
          ? displayImage(post.postMedia.first.url)
          : Stack(
          fit: StackFit.expand,
          alignment: Alignment.center, children: [
              displayImage(
                post.postMedia.first.thumbnailURL ?? '',
                hideErrorWidget: true,
              ),
              const Icon(
                CupertinoIcons.play_fill,
                color: Color(colorPrimary),
                size: 40,
              ),
            ]),
    );
  }
}
