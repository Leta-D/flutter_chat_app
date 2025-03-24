import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_api_manager.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/post_composer/post_composer.dart';
import 'package:instaflutter/instagram/ui/instagram_module/discover/discover_posts_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/grid_post/grid_post_widget.dart';

class DiscoverFeedWrapperWidget extends StatelessWidget {
  final InstagramUser currentUser;

  const DiscoverFeedWrapperWidget({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DiscoverPostsBloc(
        currentUser: currentUser,
        feedRepository: feedApiManager,
      ),
      child: DiscoverScreen(currentUser: currentUser),
    );
  }
}

class DiscoverScreen extends StatefulWidget {
  final InstagramUser currentUser;

  const DiscoverScreen({super.key, required this.currentUser});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late InstagramUser currentUser;
  late PagingController<int, InstagramPostModel> _postsController;
  // final PagingController<int, InstagramPostModel> _postsController =
  //     PagingController(firstPageKey: 0, invisibleItemsThreshold: 5);
  int pageSize = pageSizeLimit;

  @override
  void initState() {
    super.initState();
    currentUser = widget.currentUser;
    _postsController = PagingController<int, InstagramPostModel>(
      fetchPage: (pageKey) {
        final completer = Completer<List<InstagramPostModel>>();

        context.read<DiscoverPostsBloc>().add(
          FetchDiscoverFeedPosts(
            page: pageKey,
            size: pageSize,
            completer: completer,
          ),
        );

        return completer.future;
      },
      getNextPageKey: (state) =>
          state.lastPageIsEmpty ? null : state.nextIntPageKey,
    );
    // _postsController.addPageRequestListener((pageKey) {
    //   context
    //       .read<DiscoverPostsBloc>()
    //       .add(FetchDiscoverFeedPosts(page: pageKey, size: pageSize));
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<DiscoverPostsBloc, DiscoverPostsState>(
        listener: (context, state) {
          if (state is NewFeedState) {
            final isLastPage = state.posts.length < pageSize;

            final oldState = _postsController.value;
            final existing = oldState.items ?? <InstagramPostModel>[];

            final newPages = List<List<InstagramPostModel>>.from(
              oldState.pages ?? [],
            );
            final newKeys = List<int>.from(oldState.keys ?? []);

            final newPageFiltered = state.posts
                .where((m) => !existing.any((e) => e.id == m.id))
                .toList();

            if (newPageFiltered.isNotEmpty) {
              newPages.add(newPageFiltered);
              newKeys.add(state.oldPageKey + 1);
            } else {
              newKeys.add(state.oldPageKey + 1);
            }

            _postsController.value = oldState.copyWith(
              pages: newPages,
              keys: newKeys,
              hasNextPage: !isLastPage,
              isLoading: false,
              error: null,
            );
            // if (isLastPage) {
            //   _postsController.appendLastPage(state.posts);
            // } else {
            //   _postsController.appendPage(state.posts, state.oldPageKey + 1);
            // }
          } else if (state is PageErrorState) {
            // _postsController.error = state.error;
            _postsController.value = _postsController.value.copyWith(
              error: state.error,
              isLoading: false,
            );
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              _postsController.refresh();
            },
            child: PagingListener(
              controller: _postsController,
              builder: (context, state, fetchNextPage) =>
                  PagedGridView<int, InstagramPostModel>(
                    state: state,
                    fetchNextPage: fetchNextPage,
                    gridDelegate: SliverQuiltedGridDelegate(
                      crossAxisCount: 3,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                      repeatPattern: QuiltedGridRepeatPattern.same,
                      pattern: [
                        const QuiltedGridTile(2, 2),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(2, 2),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(1, 1),
                        const QuiltedGridTile(1, 1),
                      ],
                    ),
                    builderDelegate:
                        PagedChildBuilderDelegate<InstagramPostModel>(
                          invisibleItemsThreshold: 5,
                          firstPageProgressIndicatorBuilder: (context) =>
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: CircularProgressIndicator.adaptive(),
                                ),
                              ),
                          noItemsFoundIndicatorBuilder: (context) => Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32.0,
                              vertical: 150,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 120.0),
                                child: showEmptyState(
                                  'No Posts Found'.tr(),
                                  'All posts will show up here'.tr(),
                                  buttonTitle: 'Create new post'.tr(),
                                  isDarkMode: isDarkMode(context),
                                  action: () => push(
                                    context,
                                    PostComposer(currentUser: currentUser),
                                  ),
                                  colorPrimary: const Color(colorPrimary),
                                ),
                              ),
                            ),
                          ),
                          itemBuilder: (context, post, index) => GridPostWidget(
                            currentUser: currentUser,
                            index: index,
                            post: post,
                          ),
                        ),
                  ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _postsController.dispose();
    super.dispose();
  }
}
