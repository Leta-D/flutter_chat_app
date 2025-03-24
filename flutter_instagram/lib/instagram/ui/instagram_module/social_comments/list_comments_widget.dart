import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/social_comment_model.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/utils/social_comments/comments/comments_bloc.dart';
import 'package:instaflutter/core/utils/social_comments/comments/comments_data_factory.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/instagram_module/social_comments/comment_widget.dart';

class ListCommentsWidget extends StatefulWidget {
  final VoidCallback newCommentAddedCallback;
  final bool isScrollEnabled;
  final InstagramUser currentUser;

  const ListCommentsWidget({
    super.key,
    required this.newCommentAddedCallback,
    this.isScrollEnabled = true,
    required this.currentUser,
  });

  @override
  State<ListCommentsWidget> createState() => _ListCommentsWidgetState();
}

class _ListCommentsWidgetState extends State<ListCommentsWidget> {
  final TextEditingController _commentController = TextEditingController();

  late final PagingController<int, SocialCommentModel> _commentsController;
  bool isFirstCommentsPage = true;
  final CommentsDataFactory commentsDataFactory = CommentsDataFactory();
  final int pageSize = pageSizeLimit;
  int numberOfNewComments = 0;

  @override
  void initState() {
    super.initState();

    // create controller with getNextPageKey and fetchPage
    _commentsController = PagingController<int, SocialCommentModel>(
      // simple incrementing next key strategy
      getNextPageKey: (state) => (state.keys?.last ?? -1) + 1,
      fetchPage: (int pageKey) async {
        final bloc = context.read<CommentsBloc>();
        final completer = Completer<List<SocialCommentModel>>();
        late StreamSubscription sub;

        sub = bloc.stream.listen((state) {
          // when bloc emits the page for this pageKey
          if (state is NewCommentsPageState && state.oldPageKey == pageKey) {
            // return the page's items
            if (!completer.isCompleted) completer.complete(state.newPage);
            sub.cancel();
          } else if (state is CommentsPageErrorState) {
            if (!completer.isCompleted) completer.completeError(state.error);
            sub.cancel();
          }
        });

        // dispatch the fetch event (page will be returned when bloc emits NewCommentsPageState)
        bloc.add(FetchCommentsPageEvent(
            page: isFirstCommentsPage ? pageKey : pageKey + 1, size: pageSize));
        if (isFirstCommentsPage) isFirstCommentsPage = false;

        try {
          final result = await completer.future;
          return result;
        } finally {
          await sub.cancel().catchError((_) {});
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocListener<CommentsBloc, CommentsState>(
        listenWhen: (old, current) =>
            current != old && current is! TextUpdateState,
        listener: (context, state) {
          if (state is CommentAddedSuccessfully) {
            widget.newCommentAddedCallback.call();
          }
        },
        child: Column(
          children: [
            Expanded(
              flex: widget.isScrollEnabled ? 1 : 0,
              child: BlocConsumer<CommentsBloc, CommentsState>(
                listener: (context, state) {
                  // LIVE updates: merge live comments into data factory and update controller state
                  if (state is UpdateLiveCommentsState) {
                    commentsDataFactory.newLiveComments = state.liveComments;
                    final merged = commentsDataFactory.getAllComments();
                    final current = _commentsController.value;
                    // Place live comments as the first page (you can change merging strategy)
                    _commentsController.value = current.copyWith(
                      pages: [merged, ...?current.pages],
                      keys: [...?current.keys, (current.keys?.last ?? -1) + 1],
                      hasNextPage: current.hasNextPage,
                      isLoading: false,
                      error: null,
                    );
                  }

                  // NEW PAGE events: keep the local cache in sync (fetchPage already returns items to controller)
                  if (state is NewCommentsPageState) {
                    commentsDataFactory.appendHistoricalComments(state.newPage);
                    // no manual append — fetchPage returned the data and the package updated state automatically
                  } else if (state is CommentsPageErrorState) {
                    final current = _commentsController.value;
                    _commentsController.value =
                        current.copyWith(error: state.error, isLoading: false);
                  }
                },
                listenWhen: (old, current) =>
                    current != old && current is! TextUpdateState,
                buildWhen: (old, current) =>
                    current != old && current is! TextUpdateState,
                builder: (context, state) {
                  return GestureDetector(
                    onTap: () => FocusScope.of(context).unfocus(),
                    behavior: HitTestBehavior.translucent,
                    child: PagedListView<int, SocialCommentModel>(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: widget.isScrollEnabled
                          ? null
                          : const NeverScrollableScrollPhysics(),
                      state: _commentsController.value,
                      fetchNextPage: _commentsController.fetchNextPage,
                      shrinkWrap: !widget.isScrollEnabled,
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      builderDelegate:
                          PagedChildBuilderDelegate<SocialCommentModel>(
                        invisibleItemsThreshold: 5,
                        noItemsFoundIndicatorBuilder: (_) =>
                            widget.isScrollEnabled
                                ? Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Center(
                                        child: showEmptyState(
                                            'No Comments Yet.'.tr(),
                                            'Add a new comment now!'.tr())),
                                  )
                                : const SizedBox(),
                        firstPageProgressIndicatorBuilder: (_) => const Center(
                          child: CircularProgressIndicator.adaptive(),
                        ),
                        itemBuilder: (context, comment, index) => CommentWidget(
                          comment: comment,
                          currentUser: widget.currentUser,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // input row
            Visibility(
              visible: widget.isScrollEnabled,
              child: Align(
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
                            padding: const EdgeInsets.only(left: 2.0, right: 2),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: ShapeDecoration(
                                shape: OutlineInputBorder(
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(360)),
                                  borderSide: BorderSide(
                                      style: BorderStyle.none,
                                      color: Colors.grey.shade400),
                                ),
                                color: isDarkMode(context)
                                    ? Colors.grey.shade700
                                    : Colors.grey.shade200,
                              ),
                              child: TextField(
                                onChanged: (text) => context
                                    .read<CommentsBloc>()
                                    .add(TextUpdateEvent(
                                        isTextEmpty: text.isEmpty)),
                                textAlignVertical: TextAlignVertical.center,
                                controller: _commentController,
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 8),
                                  hintText: 'Add Comment to this Post'.tr(),
                                  hintStyle:
                                      TextStyle(color: Colors.grey.shade400),
                                  focusedBorder: const OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(360)),
                                      borderSide:
                                          BorderSide(style: BorderStyle.none)),
                                  enabledBorder: const OutlineInputBorder(
                                      borderRadius: BorderRadius.all(
                                          Radius.circular(360)),
                                      borderSide:
                                          BorderSide(style: BorderStyle.none)),
                                ),
                                textCapitalization:
                                    TextCapitalization.sentences,
                                maxLines: 5,
                                minLines: 1,
                                keyboardType: TextInputType.multiline,
                              ),
                            ),
                          ),
                        ),
                        BlocBuilder<CommentsBloc, CommentsState>(
                          buildWhen: (old, current) =>
                              current is TextUpdateState && old != current,
                          builder: (context, state) {
                            return IconButton(
                              icon: Icon(
                                Icons.send,
                                color: state is TextUpdateState &&
                                        state.isTextEmpty
                                    ? const Color(colorPrimary).withOpacity(.5)
                                    : const Color(colorPrimary),
                              ),
                              onPressed: () {
                                if (_commentController.text.trim().isNotEmpty) {
                                  context
                                      .read<CommentsBloc>()
                                      .add(AddNewComment(
                                        commentText:
                                            _commentController.text.trim(),
                                      ));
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
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentsController.dispose();
    super.dispose();
  }
}
