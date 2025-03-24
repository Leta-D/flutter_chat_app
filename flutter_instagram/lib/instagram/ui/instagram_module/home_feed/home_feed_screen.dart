import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/core/model/story_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/posts_data_factory.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/stories_data_factory.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/post_composer/post_composer.dart';
import 'package:instaflutter/instagram/ui/instagram_module/feed_item/feed_item.dart';
import 'package:instaflutter/instagram/ui/instagram_module/home_feed/home_feed_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/story_item/story_item.dart';

class HomeFeedScreen extends StatefulWidget {
  final InstagramUser currentUser;

  const HomeFeedScreen({super.key, required this.currentUser});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  late InstagramUser currentUser;

  // NOTE: controllers are created in initState because they need context to dispatch bloc events
  late final PagingController<int, MapEntry<String, List<StoryModel>>>
  _storiesController;
  late final PagingController<int, InstagramPostModel> _postsController;

  final StoriesDataFactory storiesDataFactory = StoriesDataFactory();
  final PostsDataFactory postsDataFactory = PostsDataFactory();
  final int pageSize = pageSizeLimit;

  @override
  void initState() {
    super.initState();
    currentUser = widget.currentUser;

    // STORIES controller: fetchPage will dispatch a bloc event and wait for the bloc to return the page
    _storiesController = PagingController<int, MapEntry<String, List<StoryModel>>>(
      // optional helper to compute next key (you can change strategy)
      getNextPageKey: (state) => (state.keys?.last ?? -1) + 1,
      fetchPage: (int pageKey) async {
        // dispatch fetch event
        final bloc = context.read<HomeFeedBloc>();

        // We'll wait for either NewStoriesPageState (matching page) or StoriesPageErrorState
        final completer = Completer<List<MapEntry<String, List<StoryModel>>>>();
        late StreamSubscription sub;
        sub = bloc.stream.listen((state) {
          if (state is NewStoriesPageState && state.oldPageKey == pageKey) {
            // convert Map -> List<MapEntry<...>>
            final list = state.newPage.entries.toList();
            if (!completer.isCompleted) completer.complete(list);
            sub.cancel();
          } else if (state is StoriesPageErrorState) {
            if (!completer.isCompleted) completer.completeError(state.error);
            sub.cancel();
          }
        });

        // fire event
        bloc.add(FetchStoriesPageEvent(page: pageKey, size: pageSize));

        try {
          final result = await completer.future;
          return result;
        } finally {
          await sub.cancel().catchError((_) {});
        }
      },
    );

    // POSTS controller: similar approach
    _postsController = PagingController<int, InstagramPostModel>(
      getNextPageKey: (state) => (state.keys?.last ?? -1) + 1,
      fetchPage: (int pageKey) async {
        final bloc = context.read<HomeFeedBloc>();
        final completer = Completer<List<InstagramPostModel>>();
        late StreamSubscription sub;
        sub = bloc.stream.listen((state) {
          if (state is NewPostsPageState && state.oldPageKey == pageKey) {
            final list = state.newPage;
            if (!completer.isCompleted) completer.complete(list);
            sub.cancel();
          } else if (state is PostsPageErrorState) {
            if (!completer.isCompleted) completer.completeError(state.error);
            sub.cancel();
          }
        });

        bloc.add(FetchPostsPageEvent(page: pageKey, size: pageSize));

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
    return Scaffold(
      body: BlocConsumer<HomeFeedBloc, HomeFeedState>(
        listener: (context, state) {
          // LIVE updates: we update our local data factories and *update the controller state*
          if (state is UpdateLiveStoriesState) {
            storiesDataFactory.newLiveStories = state.liveStories;

            // Replace pages with a single merged page that represents the current feed
            final merged = storiesDataFactory.getAllStories().entries.toList();
            final current = _storiesController.value;
            _storiesController.value = current.copyWith(
              pages: [...?current.pages, merged],
              keys: [...?current.keys, (current.keys?.last ?? -1) + 1],
              hasNextPage: current.hasNextPage,
              isLoading: false,
              error: null,
            );
          } else if (state is UpdateLivePostsState) {
            postsDataFactory.newLivePosts = state.livePosts;

            final merged = postsDataFactory.getAllPosts();
            final current = _postsController.value;
            _postsController.value = current.copyWith(
              pages: [...?current.pages, merged],
              keys: [...?current.keys, (current.keys?.last ?? -1) + 1],
              hasNextPage: current.hasNextPage,
              isLoading: false,
              error: null,
            );
          }
          // NEW PAGES: we still keep the data factory up-to-date but we DO NOT append pages here
          // because the controller.fetchPage already receives the page from the bloc and the package
          // will update its state automatically. We use these events to keep our cache in sync.
          else if (state is NewStoriesPageState) {
            storiesDataFactory.appendHistoricalStories(state.newPage);
            // no direct append here, fetchPage returned this page already.
          } else if (state is NewPostsPageState) {
            postsDataFactory.appendHistoricalPosts(state.newPage);
            // no direct append here, fetchPage returned this page already.
          }
          // ERRORS: set the controller state's error so UI shows the error indicators
          else if (state is StoriesPageErrorState) {
            final current = _storiesController.value;
            _storiesController.value = current.copyWith(
              error: state.error,
              isLoading: false,
            );
          } else if (state is PostsPageErrorState) {
            final current = _postsController.value;
            _postsController.value = current.copyWith(
              error: state.error,
              isLoading: false,
            );
          }
          // Other actions (delete/report/block) — update controllers items/pages accordingly
          else if (state is PostDeletedState) {
            // remove post from flattened items and rebuild pages (simple approach: filter all pages)
            final current = _postsController.value;
            final filteredPages = current.pages
                ?.map(
                  (page) => page.where((p) => p.id != state.postID).toList(),
                )
                .toList();
            _postsController.value = current.copyWith(
              pages: filteredPages,
              isLoading: false,
              error: null,
            );

            context.read<LoadingCubit>().hideLoading();
            showSnackBar(context, 'Post has been deleted.'.tr());
          } else if (state is UserReportDoneState) {
            context.read<LoadingCubit>().hideLoading();
            showSnackBar(context, state.message);

            // Remove reported user's posts & stories
            final postsCurrent = _postsController.value;
            final postsFilteredPages = postsCurrent.pages
                ?.map(
                  (page) => page
                      .where((p) => p.authorID != state.reportedUserID)
                      .toList(),
                )
                .toList();
            _postsController.value = postsCurrent.copyWith(
              pages: postsFilteredPages,
              isLoading: false,
              error: null,
            );

            final storiesCurrent = _storiesController.value;
            final storiesFilteredPages = storiesCurrent.pages
                ?.map(
                  (page) => page
                      .where((entry) => entry.key != state.reportedUserID)
                      .toList(),
                )
                .toList();
            _storiesController.value = storiesCurrent.copyWith(
              pages: storiesFilteredPages,
              isLoading: false,
              error: null,
            );
          } else if (state is BlockUserErrorState) {
            context.read<LoadingCubit>().hideLoading();
            showSnackBar(context, state.errorMessage);
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              // Paging package will call the controllers' refresh internally,
              // but we explicitly call refresh to reset.
              _storiesController.refresh();
              _postsController.refresh();
            },
            child: CustomScrollView(
              slivers: [
                // STORIES strip
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 250,
                    child: PagingListener<int, MapEntry<String, List<StoryModel>>>(
                      controller: _storiesController,
                      builder: (context, pagingState, fetchNextPage) => Expanded(
                        child:
                            PagedListView<
                              int,
                              MapEntry<String, List<StoryModel>>
                            >(
                              state: pagingState,
                              fetchNextPage: fetchNextPage,
                              scrollDirection: Axis.horizontal,
                              shrinkWrap: true,
                              builderDelegate:
                                  PagedChildBuilderDelegate<
                                    MapEntry<String, List<StoryModel>>
                                  >(
                                    invisibleItemsThreshold: 5,
                                    noItemsFoundIndicatorBuilder: (_) => Align(
                                      alignment: Alignment.centerLeft,
                                      child: StoryItem(
                                        currentUser: currentUser,
                                        storiesAuthor: currentUser,
                                        storiesList: const [],
                                      ),
                                    ),
                                    firstPageProgressIndicatorBuilder: (_) =>
                                        const Center(
                                          child:
                                              CircularProgressIndicator.adaptive(),
                                        ),
                                    itemBuilder: (context, entry, index) =>
                                        StoryItem(
                                          currentUser: currentUser,
                                          storiesList: entry.value,
                                          storiesAuthor: entry.value.isEmpty
                                              ? currentUser
                                              : entry.value.first.author,
                                        ),
                                  ),
                            ),
                      ),
                    ),
                  ),
                ),

                // POSTS list (sliver)
                PagingListener<int, InstagramPostModel>(
                  controller: _postsController,
                  builder: (context, pagingState, fetchNextPage) =>
                      PagedSliverList<int, InstagramPostModel>(
                        state: pagingState,
                        fetchNextPage: fetchNextPage,
                        builderDelegate:
                            PagedChildBuilderDelegate<InstagramPostModel>(
                              animateTransitions: true,
                              invisibleItemsThreshold: 5,
                              noItemsFoundIndicatorBuilder: (context) =>
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32.0,
                                      vertical: 150,
                                    ),
                                    child: Center(
                                      child: showEmptyState(
                                        'No Posts Found'.tr(),
                                        'All your feed posts will show up here'
                                            .tr(),
                                        buttonTitle: 'Create new post'.tr(),
                                        isDarkMode: isDarkMode(context),
                                        action: () => push(
                                          context,
                                          PostComposer(
                                            currentUser: currentUser,
                                          ),
                                        ),
                                        colorPrimary: const Color(colorPrimary),
                                      ),
                                    ),
                                  ),
                              firstPageProgressIndicatorBuilder: (context) =>
                                  const Center(
                                    child: CircularProgressIndicator.adaptive(),
                                  ),
                              itemBuilder: (context, post, index) => FeedItem(
                                currentUser: currentUser,
                                instagramPostModel: post,
                              ),
                            ),
                      ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _storiesController.dispose();
    _postsController.dispose();
    super.dispose();
  }
}
