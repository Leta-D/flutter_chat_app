import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/core/model/story_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/ui/container/container_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/story_page/story_page.dart';

class StoryItem extends StatefulWidget {
  final List<StoryModel> storiesList;
  final User storiesAuthor;
  final InstagramUser currentUser;

  const StoryItem(
      {super.key,
      required this.storiesList,
      required this.storiesAuthor,
      required this.currentUser});

  @override
  State<StoryItem> createState() => _StoryItemState();
}

class _StoryItemState extends State<StoryItem> {
  late InstagramUser currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = widget.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, left: 4, right: 4),
      child: InkWell(
        onTap: () => widget.storiesList.isNotEmpty
            ? push(context, StoryPage(stories: widget.storiesList))
            : _showStoryMenu(),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: const Color(colorPrimary), width: 2)),
              child: displayCircleImage(
                  widget.storiesAuthor.profilePictureURL, 50, false),
            ),
            Expanded(
              child: SizedBox(
                width: 75,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8.0, left: 8, right: 8),
                  child: Text(
                    widget.storiesAuthor.userID == currentUser.userID
                        ? 'My Story'.tr()
                        : widget.storiesAuthor.firstName,
                    style: const TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _showStoryMenu() {
    showCupertinoModalPopup(
      context: context,
      builder: (builderContext) => CupertinoActionSheet(
        title: Text(
          'Social Story'.tr(),
          style: const TextStyle(fontSize: 18.0),
        ),
        message: const Text(
          'Add To Your Story',
          style: TextStyle(fontSize: 15.0),
        ).tr(),
        actions: [
          CupertinoActionSheetAction(
            isDefaultAction: false,
            onPressed: () {
              Navigator.pop(builderContext);
              context.read<ContainerBloc>().add(
                  AddMediaToStoryEvent(isGallerySource: true, isImage: true));
            },
            child: const Text('Choose image from gallery').tr(),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: false,
            onPressed: () {
              Navigator.pop(builderContext);
              context.read<ContainerBloc>().add(
                  AddMediaToStoryEvent(isGallerySource: false, isImage: true));
            },
            child: const Text('Take a picture').tr(),
          ),
          CupertinoActionSheetAction(
            isDefaultAction: false,
            onPressed: () {
              Navigator.pop(builderContext);
              context.read<ContainerBloc>().add(
                  AddMediaToStoryEvent(isGallerySource: true, isImage: false));
            },
            child: const Text('Choose video from gallery').tr(),
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: false,
            onPressed: () {
              Navigator.pop(builderContext);
              context.read<ContainerBloc>().add(
                  AddMediaToStoryEvent(isGallerySource: false, isImage: false));
            },
            child: const Text('Record video').tr(),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel').tr(),
          onPressed: () {
            Navigator.pop(builderContext);
          },
        ),
      ),
    );
  }
}
