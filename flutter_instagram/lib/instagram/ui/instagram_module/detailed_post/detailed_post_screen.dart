import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/utils/social_comments/api/comments_api_manager.dart';
import 'package:instaflutter/core/utils/social_comments/comments/comments_bloc.dart';
import 'package:instaflutter/core/utils/user_report/api/api_manager.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_api_manager.dart';
import 'package:instaflutter/instagram/ui/instagram_module/feed_item/feed_item.dart';
import 'package:instaflutter/instagram/ui/instagram_module/home_feed/home_feed_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/social_comments/list_comments_widget.dart';

class DetailedPostScreen extends StatefulWidget {
  final InstagramPostModel post;
  final InstagramUser currentUser;

  const DetailedPostScreen({
    super.key,
    required this.post,
    required this.currentUser,
  });

  @override
  State<DetailedPostScreen> createState() => _DetailedPostScreenState();
}

class _DetailedPostScreenState extends State<DetailedPostScreen> {
  final TextEditingController _commentController = TextEditingController();
  late InstagramUser currentUser;

  @override
  void initState() {
    super.initState();
    currentUser = widget.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => CommentsBloc(
            postID: widget.post.id,
            currentUser: currentUser,
            commentsRepository: commentsApiManager,
          ),
        ),
        BlocProvider(
          create: (context) => HomeFeedBloc(
            currentUser: currentUser,
            feedRepository: feedApiManager,
            userReportRepository: userReportingApiManager,
            fromDetailedPostView: true,
          ),
        ),
      ],
      child: Builder(builder: (builderContext) {
        return BlocListener<HomeFeedBloc, HomeFeedState>(
          listener: (context, state) {
            if (state is PostDeletedState) {
              Navigator.pop(context);
              context.read<LoadingCubit>().hideLoading();
              showSnackBar(context, 'Post has been deleted.'.tr());
            } else if (state is UserReportDoneState) {
              Navigator.pop(context);
              context.read<LoadingCubit>().hideLoading();
              showSnackBar(context, state.message);
            } else if (state is BlockUserErrorState) {
              context.read<LoadingCubit>().hideLoading();
              showSnackBar(context, state.errorMessage);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                '{}\'s Post'.tr(args: [(widget.post.author.firstName)]),
              ).tr(),
            ),
            body: SafeArea(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.only(bottom: 55),
                    child: Column(
                      children: [
                        BlocConsumer<CommentsBloc, CommentsState>(
                          listener: (context, state) {
                            if (state is CommentAddedSuccessfully) {
                              widget.post.commentCount += 1;
                            }
                          },
                          builder: (context, state) {
                            return FeedItem(
                              instagramPostModel: widget.post,
                              currentUser: currentUser,
                              isDetailedPost: true,
                            );
                          },
                        ),
                        ListCommentsWidget(
                            currentUser: currentUser,
                            isScrollEnabled: false,
                            newCommentAddedCallback: () {}),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      color: isDarkMode(context)
                          ? Colors.grey[850]
                          : Colors.grey.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Expanded(
                                child: Padding(
                                    padding: const EdgeInsets.only(
                                        left: 2.0, right: 2),
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: ShapeDecoration(
                                        shape: OutlineInputBorder(
                                            borderRadius:
                                                const BorderRadius.all(
                                              Radius.circular(360),
                                            ),
                                            borderSide: BorderSide(
                                                style: BorderStyle.none,
                                                color: Colors.grey.shade400)),
                                        color: isDarkMode(context)
                                            ? Colors.grey.shade700
                                            : Colors.grey.shade200,
                                      ),
                                      child: TextField(
                                        onChanged: (text) => builderContext
                                            .read<CommentsBloc>()
                                            .add(TextUpdateEvent(
                                                isTextEmpty: text.isEmpty)),
                                        textAlignVertical:
                                            TextAlignVertical.center,
                                        controller: _commentController,
                                        decoration: InputDecoration(
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 8, horizontal: 8),
                                          hintText:
                                              'Add Comment to this Post'.tr(),
                                          hintStyle: TextStyle(
                                              color: Colors.grey.shade400),
                                          focusedBorder:
                                              const OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                    Radius.circular(360),
                                                  ),
                                                  borderSide: BorderSide(
                                                      style: BorderStyle.none)),
                                          enabledBorder:
                                              const OutlineInputBorder(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                    Radius.circular(360),
                                                  ),
                                                  borderSide: BorderSide(
                                                      style: BorderStyle.none)),
                                        ),
                                        textCapitalization:
                                            TextCapitalization.sentences,
                                        maxLines: 5,
                                        minLines: 1,
                                        keyboardType: TextInputType.multiline,
                                      ),
                                    ))),
                            BlocBuilder<CommentsBloc, CommentsState>(
                              buildWhen: (old, current) =>
                                  current is TextUpdateState && old != current,
                              builder: (context, state) {
                                return IconButton(
                                  icon: Icon(
                                    Icons.send,
                                    color: state is TextUpdateState &&
                                            state.isTextEmpty
                                        ? const Color(colorPrimary)
                                            .withOpacity(.5)
                                        : const Color(colorPrimary),
                                  ),
                                  onPressed: () {
                                    if (_commentController.text
                                        .trim()
                                        .isNotEmpty) {
                                      builderContext.read<CommentsBloc>().add(
                                          AddNewComment(
                                              commentText: _commentController
                                                  .text
                                                  .trim()));
                                      _commentController.clear();
                                      FocusScope.of(context).unfocus();
                                    }
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }
}
