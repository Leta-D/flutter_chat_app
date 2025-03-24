import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/ui/full_screen_image_viewer/full_screen_image_viewer.dart';
import 'package:instaflutter/core/ui/full_screen_video_viewer/full_screen_video_viewer.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/utils/user_report/api/user_report_repository.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/core/model/media_container.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:instaflutter/instagram/ui/instagram_module/detailed_post/detailed_post_screen.dart';
import 'package:instaflutter/instagram/ui/instagram_module/feed_item/feed_item_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/home_feed/home_feed_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/social_comments/social_comments_sheet.dart';
import 'package:instaflutter/instagram/ui/profile/profile/profile_screen.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class FeedItem extends StatefulWidget {
  final InstagramPostModel instagramPostModel;
  final InstagramUser currentUser;
  final VoidCallback? postScreenPop;
  final bool isDetailedPost;

  const FeedItem({
    super.key,
    required this.instagramPostModel,
    required this.currentUser,
    this.postScreenPop,
    this.isDetailedPost = false,
  });

  @override
  State<FeedItem> createState() => _FeedItemState();
}

class _FeedItemState extends State<FeedItem> {
  late InstagramPostModel instagramPostModel;
  late InstagramUser currentUser;
  PageController? _postMediaController;

  @override
  void initState() {
    super.initState();
    instagramPostModel = widget.instagramPostModel;
    currentUser = widget.currentUser;
    if (instagramPostModel.postMedia.isNotEmpty) {
      _postMediaController = PageController(initialPage: 0);
    }
  }

  @override
  void dispose() {
    _postMediaController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FeedItemBloc(),
      child: Builder(
        builder: (builderContext) {
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: widget.isDetailedPost
                ? null
                : () => push(
                    context,
                    DetailedPostScreen(
                      post: instagramPostModel,
                      currentUser: currentUser,
                    ),
                  ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 12),
                      Row(
                        mainAxisSize: MainAxisSize.max,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(width: 12),
                          GestureDetector(
                            onTap: () => push(
                              context,
                              ProfileWrapperWidget(
                                profileID: instagramPostModel.authorID,
                                currentUser: currentUser,
                                fromContainer: false,
                              ),
                            ),
                            child: displayCircleImage(
                              instagramPostModel.author.profilePictureURL,
                              35,
                              false,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  instagramPostModel.author.fullName(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                                if (instagramPostModel.location.isNotEmpty &&
                                    instagramPostModel.location !=
                                        'Unknown Location')
                                  const SizedBox(height: 2),
                                if (instagramPostModel.location.isNotEmpty &&
                                    instagramPostModel.location !=
                                        'Unknown Location')
                                  Text(instagramPostModel.location),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (instagramPostModel.postMedia.isNotEmpty)
                        SizedBox(
                          height: 350,
                          child: Stack(
                            children: [
                              PageView.builder(
                                controller: _postMediaController,
                                itemCount: instagramPostModel.postMedia.length,
                                itemBuilder: (context, index) {
                                  MediaContainer postMedia =
                                      instagramPostModel.postMedia[index];
                                  if (postMedia.mime.contains('video')) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        image:
                                            postMedia.thumbnailURL != null &&
                                                postMedia
                                                    .thumbnailURL!
                                                    .isNotEmpty
                                            ? DecorationImage(
                                                image: Image.network(
                                                  postMedia.thumbnailURL!,
                                                ).image,
                                              )
                                            : null,
                                      ),
                                      child: Center(
                                        child: FloatingActionButton(
                                          backgroundColor: Colors.white54,
                                          heroTag: instagramPostModel.id,
                                          onPressed: () => push(
                                            context,
                                            FullScreenVideoViewer(
                                              videoUrl: postMedia.url,
                                              heroTag: instagramPostModel.id,
                                            ),
                                          ),
                                          child: const Icon(
                                            CupertinoIcons.play_arrow_solid,
                                          ),
                                        ),
                                      ),
                                    );
                                  } else if (postMedia.mime.contains('image')) {
                                    return GestureDetector(
                                      onTap: () {
                                        List<String> postImages =
                                            instagramPostModel.postMedia
                                                .where(
                                                  (element) =>
                                                      element.mime == 'image',
                                                )
                                                .map((e) => e.url)
                                                .toList();
                                        if (postImages.length > 1) {
                                          push(
                                            context,
                                            FullScreenImageViewer(
                                              imageUrl: postMedia.url,
                                              galleryImagesList: postImages,
                                              index: index,
                                            ),
                                          );
                                        } else {
                                          push(
                                            context,
                                            FullScreenImageViewer(
                                              imageUrl: postMedia.url,
                                            ),
                                          );
                                        }
                                      },
                                      child: displayImage(postMedia.url),
                                    );
                                  } else {
                                    return const SizedBox();
                                  }
                                },
                              ),
                              if (instagramPostModel.postMedia.length > 1)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 30.0),
                                  child: Align(
                                    alignment: Alignment.bottomCenter,
                                    child: SmoothPageIndicator(
                                      controller: _postMediaController!,
                                      count:
                                          instagramPostModel.postMedia.length,
                                      effect: ScrollingDotsEffect(
                                        dotWidth: 6,
                                        dotHeight: 6,
                                        dotColor: isDarkMode(context)
                                            ? Colors.white54
                                            : Colors.black54,
                                        activeDotColor: const Color(
                                          colorPrimary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      BlocConsumer<FeedItemBloc, FeedItemState>(
                        listener: (context, state) {
                          if (state is PostUpdatedState) {
                            instagramPostModel = state.instagramPostModel;
                          }
                        },
                        builder: (context, state) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const SizedBox(width: 12),
                                  GestureDetector(
                                    child: Icon(
                                      instagramPostModel.isLoved
                                          ? CupertinoIcons.heart_fill
                                          : CupertinoIcons.heart,
                                      color: instagramPostModel.isLoved
                                          ? Colors.redAccent
                                          : null,
                                    ),
                                    onTap: () {
                                      context.read<HomeFeedBloc>().add(
                                        AddPostReactionEvent(
                                          postID: instagramPostModel.id,
                                          reaction: 'love',
                                        ),
                                      );
                                      instagramPostModel.isLoved =
                                          !instagramPostModel.isLoved;
                                      instagramPostModel.isLoved
                                          ? instagramPostModel.reactionsCount++
                                          : instagramPostModel.reactionsCount--;
                                      builderContext.read<FeedItemBloc>().add(
                                        PostUpdatedEvent(
                                          instagramPostModel:
                                              instagramPostModel,
                                        ),
                                      );
                                    },
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: InkWell(
                                      onTap: widget.isDetailedPost
                                          ? null
                                          : () => _showCommentsSheet(
                                              instagramPostModel.id,
                                              builderContext,
                                            ),
                                      child: Icon(
                                        CupertinoIcons.conversation_bubble,
                                        size: 20,
                                        color: isDarkMode(context)
                                            ? Colors.grey.shade200
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (instagramPostModel.reactionsCount.round() !=
                                  0)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 12,
                                    right: 12,
                                  ),
                                  child: Text(
                                    'Likes ${instagramPostModel.reactionsCount.round()}',
                                    style: TextStyle(
                                      color: isDarkMode(context)
                                          ? Colors.white
                                          : Colors.black,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ).tr(),
                                ),
                              if (instagramPostModel.postText.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    8,
                                    12,
                                    0,
                                  ),
                                  child: RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                        color: isDarkMode(context)
                                            ? Colors.grey[200]
                                            : Colors.grey[900],
                                      ),
                                      children: [
                                        TextSpan(
                                          text: instagramPostModel
                                              .author
                                              .firstName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              ' ${instagramPostModel.postText}',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              if (instagramPostModel.commentCount.round() !=
                                      0 &&
                                  !widget.isDetailedPost)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    8,
                                    12,
                                    0,
                                  ),
                                  child: Text(
                                    instagramPostModel.commentCount != 1
                                        ? 'View all ${instagramPostModel.commentCount.round()} comments'
                                        : 'View one comment',
                                  ).tr(),
                                ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  8,
                                  12,
                                  4,
                                ),
                                child: Text(
                                  formatTimestamp(instagramPostModel.createdAt),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  Positioned.directional(
                    textDirection: Directionality.of(context),
                    top: 0,
                    end: 0,
                    child: IconButton(
                      icon: const Icon(
                        CupertinoIcons.ellipsis,
                        color: Colors.grey,
                      ),
                      onPressed: () => _postSettingsMenu(instagramPostModel),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  _showCommentsSheet(String postID, BuildContext builderContext) async {
    int numberOfNewComments = 0;
    await showModalBottomSheet(
      isScrollControlled: true,
      enableDrag: true,
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: SocialCommentsSheet(
          postID: postID,
          currentUser: currentUser,
          newCommentAddedCallback: () {
            numberOfNewComments += 1;
          },
        ),
      ),
    );
    if (numberOfNewComments != 0) {
      instagramPostModel.commentCount += numberOfNewComments;
      if (!mounted) return;
      builderContext.read<FeedItemBloc>().add(
        PostUpdatedEvent(instagramPostModel: instagramPostModel),
      );
    }
  }

  _postSettingsMenu(InstagramPostModel post) {
    showCupertinoModalPopup(
      context: context,
      builder: (builderContext) => CupertinoActionSheet(
        message: const Text(
          'Post Settings',
          style: TextStyle(fontSize: 15.0),
        ).tr(),
        actions: [
          if (currentUser.userID != instagramPostModel.authorID)
            CupertinoActionSheetAction(
              child: const Text('Block').tr(),
              onPressed: () {
                Navigator.pop(builderContext);
                context.read<LoadingCubit>().showLoading(
                  context,
                  'Blocking user...'.tr(),
                  false,
                  const Color(colorPrimary),
                );
                context.read<HomeFeedBloc>().add(
                  BlockUserEvent(
                    targetUser: instagramPostModel.author,
                    action: blockUserAction,
                  ),
                );
                widget.postScreenPop?.call();
              },
            ),
          if (currentUser.userID != instagramPostModel.authorID)
            CupertinoActionSheetAction(
              child: const Text('Report Post').tr(),
              onPressed: () {
                Navigator.pop(builderContext);
                context.read<LoadingCubit>().showLoading(
                  context,
                  'Reporting post...'.tr(),
                  false,
                  const Color(colorPrimary),
                );
                context.read<HomeFeedBloc>().add(
                  BlockUserEvent(
                    targetUser: instagramPostModel.author,
                    action: reportUserAction,
                  ),
                );
                widget.postScreenPop?.call();
              },
            ),
          CupertinoActionSheetAction(
            child: const Text('Share Post').tr(),
            onPressed: () {
              Navigator.pop(builderContext);
              String shareMessage = post.postText;
              if (post.postMedia.isNotEmpty) {
                List<String> paths = [];
                for (int i = 0; i < post.postMedia.length; i++) {
                  paths.add(post.postMedia[i].url);
                }
                shareMessage += '\nPost Media: ${paths.toString()}';
              }
              String shareSubject =
                  '${post.author.fullName()}\'s Post on $appName';
              sharePost(shareMessage, shareSubject);
            },
          ),
          if (currentUser.userID == instagramPostModel.authorID)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.pop(builderContext);
                context.read<LoadingCubit>().showLoading(
                  context,
                  'Deleting Post...'.tr(),
                  false,
                  const Color(colorPrimary),
                );
                context.read<HomeFeedBloc>().add(
                  DeletePostEvent(postID: post.id),
                );
                widget.postScreenPop?.call();
              },
              child: const Text('Delete Post').tr(),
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
