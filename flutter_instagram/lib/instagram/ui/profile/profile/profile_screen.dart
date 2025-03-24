import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/ui/chat/chat/chat_screen.dart';
import 'package:instaflutter/core/utils/user_report/api/api_manager.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/core/model/contact_model.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/instagram/model/instagram_profile_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/ui/auth/authentication_bloc.dart';
import 'package:instaflutter/core/ui/chat/api/chat_api_manager.dart';
import 'package:instaflutter/instagram/ui/contacts/api/api_manager.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:instaflutter/instagram/ui/contacts/contacts/contacts_bloc.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_api_manager.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/posts_data_factory.dart';
import 'package:instaflutter/instagram/ui/instagram_module/createPost/post_composer/post_composer.dart';
import 'package:instaflutter/instagram/ui/instagram_module/grid_post/grid_post_widget.dart';
import 'package:instaflutter/instagram/ui/instagram_module/home_feed/home_feed_bloc.dart';
import 'package:instaflutter/instagram/ui/notifications/notifications_screen.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_api_manager.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/instagram/ui/profile/display_users/display_users_bloc.dart';
import 'package:instaflutter/instagram/ui/profile/display_users/display_users_screen.dart';
import 'package:instaflutter/instagram/ui/profile/profile/profile_bloc.dart';
import 'package:instaflutter/instagram/ui/profile/profile_settings/profile_settings_screen.dart';

class ProfileWrapperWidget extends StatelessWidget {
  final InstagramUser currentUser;
  final String profileID;
  final bool fromContainer;

  const ProfileWrapperWidget(
      {super.key,
      required this.currentUser,
      required this.profileID,
      required this.fromContainer});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => ProfileBloc(
              profileRepository: profileApiManager,
              feedRepository: feedApiManager,
              currentUser: currentUser,
            ),
          ),
          if (!fromContainer)
            BlocProvider(
              create: (context) => HomeFeedBloc(
                currentUser: currentUser,
                feedRepository: feedApiManager,
                userReportRepository: userReportingApiManager,
              ),
            ),
          BlocProvider(
            create: (context) => ContactsBloc(
              currentUser: currentUser,
              chatRepository: chatApiManager,
              contactsRepository: contactsApiManager,
            ),
          ),
        ],
        child: ProfileScreen(
          currentUser: currentUser,
          fromContainer: fromContainer,
          profileID: profileID,
        ),
      );
}

class ProfileScreen extends StatefulWidget {
  final InstagramUser currentUser;
  final bool fromContainer;
  final String profileID;

  const ProfileScreen(
      {super.key,
      required this.currentUser,
      required this.fromContainer,
      required this.profileID});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late InstagramUser currentUser;
  late String profileID;
  late InstagramProfileModel profileModel;

  late final PagingController<int, InstagramPostModel> _postsController;

  // Map of pending completers for pageKey -> completer
  final Map<int, Completer<List<InstagramPostModel>>> _pendingFetchCompleters =
      {};

  bool isFirstPostsPage = true;
  PostsDataFactory postsDataFactory = PostsDataFactory();
  int pageSize = pageSizeLimit;

  @override
  void initState() {
    super.initState();
    currentUser = widget.currentUser;
    profileID = widget.profileID;

    // Kick off profile load
    context.read<ProfileBloc>().add(FetchProfileEvent(
          profileID: profileID,
          viewerID: currentUser.userID,
        ));

    _postsController = PagingController<int, InstagramPostModel>(
      getNextPageKey: (PagingState<int, InstagramPostModel> state) {
        final last = state.keys?.last ?? -2; // -2 + 1 => -1 first page
        return last + 1;
      },
      fetchPage: (int pageKey) {
        final completer = Completer<List<InstagramPostModel>>();
        _pendingFetchCompleters[pageKey] = completer;

        // Keep old behaviour: first page uses pageKey, later pages use pageKey + 1
        final pageToRequest = isFirstPostsPage ? pageKey : pageKey + 1;
        if (isFirstPostsPage) isFirstPostsPage = false;

        context.read<ProfileBloc>().add(FetchProfilePostsPageEvent(
              profileID: profileID,
              page: pageToRequest,
              size: pageSize,
            ));

        return completer.future;
      },
    );
  }

  @override
  void dispose() {
    // complete pending completers with error so futures don't hang
    for (final c in _pendingFetchCompleters.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('Disposed before completion'));
      }
    }
    _pendingFetchCompleters.clear();

    _postsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContactsBloc, ContactsState>(
      listener: (context, state) {
        if (state is ContactTapState) {
          push(
              context,
              ChatWrapperWidget(
                channelDataModel: state.channelDataModel,
                currentUser: currentUser,
                colorAccent: const Color(colorAccent),
                colorPrimary: const Color(colorPrimary),
              ));
        }
      },
      child: Scaffold(
        appBar: widget.fromContainer
            ? null
            : AppBar(
                title: const Text('Profile').tr(),
                actions: [
                  if (currentUser.userID == profileID)
                    IconButton(
                      tooltip: 'Notifications'.tr(),
                      icon: const Icon(
                        CupertinoIcons.bell_fill,
                        color: Color(colorPrimary),
                      ),
                      onPressed: () => push(context,
                          NotificationsWrapperWidget(currentUser: currentUser)),
                    ),
                ],
              ),
        body: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state is ProfileReadyState) {
              profileModel = state.profileModel;
            } else if (state is UpdatedUserState) {
              context.read<LoadingCubit>().hideLoading();
              context.read<AuthenticationBloc>().user = state.updatedUser;
              currentUser = state.updatedUser;
              profileModel.profileUser = currentUser;
            } else if (state is UploadingImageState) {
              context.read<LoadingCubit>().showLoading(
                    context,
                    'Uploading image...'.tr(),
                    false,
                    const Color(colorPrimary),
                  );
            } else if (state is UpdateLiveProfilePostsState) {
              // Replace entire flattened list with live posts
              postsDataFactory.newLivePosts = state.livePosts;
              final all = postsDataFactory.getAllPosts();

              _postsController.value = _postsController.value.copyWith(
                pages: [all],
                keys: null,
                hasNextPage: _postsController.hasNextPage,
                error: null,
                isLoading: false,
              );
            } else if (state is NewProfilePostsPageState) {
              final isLastPage = state.newPage.length < pageSize;

              // If a pending completer for that oldPageKey exists, complete it (normal flow).
              final completer =
                  _pendingFetchCompleters.remove(state.oldPageKey);
              if (completer != null && !completer.isCompleted) {
                completer.complete(state.newPage);
              } else {
                // No matching completer (maybe BLoC pushed page outside fetchPage). Append manually.
                final newPages = [...?_postsController.pages, state.newPage];
                final newKeys = [...?_postsController.keys, state.oldPageKey];
                _postsController.value = _postsController.value.copyWith(
                  pages: newPages,
                  keys: newKeys,
                  hasNextPage: !isLastPage,
                  error: null,
                  isLoading: false,
                );
              }

              postsDataFactory.appendHistoricalPosts(state.newPage);
            } else if (state is ProfilePostsPageErrorState) {
              // Complete any pending completers with error
              if (_pendingFetchCompleters.isNotEmpty) {
                for (final c in _pendingFetchCompleters.values) {
                  if (!c.isCompleted) {
                    c.completeError(state.error ?? Exception('Unknown error'));
                  }
                }
                _pendingFetchCompleters.clear();
              }

              _postsController.value = _postsController.value
                  .copyWith(error: state.error, isLoading: false);
            }
          },
          builder: (context, state) {
            if (state is LoadingProfileState) {
              return const Center(
                child: CircularProgressIndicator.adaptive(),
              );
            }
            return RefreshIndicator(
              onRefresh: () async {
                context.read<ProfileBloc>().add(FetchProfileEvent(
                      profileID: profileID,
                      viewerID: currentUser.userID,
                    ));
                isFirstPostsPage = true;
                _postsController.refresh();
              },
              child: SafeArea(
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: currentUser.userID == profileID
                                  ? () => _onCameraClick(context)
                                  : null,
                              child: displayCircleImage(
                                profileModel.profileUser.profilePictureURL,
                                120,
                                false,
                              ),
                            ),
                            ProfileStatsWidget(
                              title: 'Posts'.tr(),
                              count: profileModel.profileUser.postCount,
                              profileUser: profileModel.profileUser,
                              currentUserID: currentUser.userID,
                              screenType: null,
                            ),
                            ProfileStatsWidget(
                              title: 'Followers'.tr(),
                              count: profileModel
                                  .profileUser.inboundFriendshipCount,
                              profileUser: profileModel.profileUser,
                              currentUserID: currentUser.userID,
                              screenType: ScreenType.inbound,
                            ),
                            ProfileStatsWidget(
                              title: 'Following',
                              count: profileModel
                                  .profileUser.outboundFriendshipCount,
                              profileUser: profileModel.profileUser,
                              currentUserID: currentUser.userID,
                              screenType: ScreenType.outbound,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            profileModel.profileUser.fullName(),
                            style: TextStyle(
                              color: isDarkMode(context)
                                  ? Colors.grey.shade200
                                  : Colors.black,
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                            // overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 16, right: 16, bottom: 16),
                        child: BlocBuilder<ContactsBloc, ContactsState>(
                          buildWhen: (old, current) =>
                              old != current &&
                              current is FriendRequestSentState,
                          builder: (context, state) {
                            if (state is FriendRequestSentState) {
                              profileModel.actionButtonType = 'message';
                            }
                            return TextButton(
                              onPressed: () {
                                if (profileModel.actionButtonType ==
                                    'settings') {
                                  push(
                                      context,
                                      ProfileSettingsWrapperWidget(
                                          currentUser: currentUser));
                                } else if (profileModel.actionButtonType ==
                                    'message') {
                                  context.read<ContactsBloc>().add(
                                      ContactTapEvent(
                                          contact: ContactModel(
                                              user: profileModel.profileUser)));
                                } else if (profileModel.actionButtonType ==
                                    'add') {
                                  context.read<ContactsBloc>().add(
                                      ContactButtonClickEvent(
                                          contact: ContactModel(
                                              user: profileModel.profileUser)));
                                }
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: isDarkMode(context)
                                    ? Colors.grey.shade900
                                    : Colors.grey.shade50,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                backgroundColor: const Color(colorPrimary),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              child:
                                  Text(profileModel.getActionButtonText().tr()),
                            );
                          },
                        ),
                      ),
                    ),
                    // HomeFeedBloc consumer that interacts with posts controller
                    BlocConsumer<HomeFeedBloc, HomeFeedState>(
                      listener: (context, state) {
                        if (state is PostDeletedState) {
                          // Remove the post across all pages
                          final List<List<InstagramPostModel>> newPages =
                              _postsController.pages
                                      ?.map((page) => page
                                          .where(
                                              (post) => post.id != state.postID)
                                          .toList())
                                      .where((p) => p.isNotEmpty)
                                      .toList() ??
                                  [];

                          _postsController.value =
                              _postsController.value.copyWith(pages: newPages);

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
                      builder: (context, state) {
                        // Wrap sliver grid inside PagingListener
                        return PagingListener<int, InstagramPostModel>(
                          controller: _postsController,
                          builder: (context, pagingState, fetchNextPage) {
                            return PagedSliverGrid<int, InstagramPostModel>(
                              state: pagingState,
                              fetchNextPage: fetchNextPage,
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3,
                                      childAspectRatio: .8,
                                      crossAxisSpacing: 6,
                                      mainAxisSpacing: 6),
                              builderDelegate:
                                  PagedChildBuilderDelegate<InstagramPostModel>(
                                animateTransitions: true,
                                invisibleItemsThreshold: 5,
                                noItemsFoundIndicatorBuilder: (context) =>
                                    Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 32.0, vertical: 32),
                                  child: Center(
                                    child: showEmptyState(
                                      'No Posts Found'.tr(),
                                      currentUser.userID == profileID
                                          ? 'All your posts will show up here'
                                              .tr()
                                          : '{} haven\'t published any posts.'
                                              .tr(args: [
                                              (profileModel
                                                  .profileUser.firstName)
                                            ]),
                                      buttonTitle: 'Create new post'.tr(),
                                      isDarkMode: isDarkMode(context),
                                      action: currentUser.userID == profileID
                                          ? () => push(
                                              context,
                                              PostComposer(
                                                  currentUser: currentUser))
                                          : null,
                                      colorPrimary: const Color(colorPrimary),
                                    ),
                                  ),
                                ),
                                firstPageProgressIndicatorBuilder: (context) =>
                                    const Center(
                                  child: CircularProgressIndicator.adaptive(),
                                ),
                                itemBuilder: (context, post, index) =>
                                    GridPostWidget(
                                        currentUser: currentUser,
                                        post: post,
                                        index: index),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  _onCameraClick(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (actionSheetContext) => CupertinoActionSheet(
        message: const Text(
          'Manage Profile Picture',
          style: TextStyle(fontSize: 15.0),
        ).tr(),
        actions: [
          if (currentUser.profilePictureURL.isNotEmpty)
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () async {
                Navigator.pop(actionSheetContext);
                context.read<LoadingCubit>().showLoading(
                      context,
                      'Removing picture...'.tr(),
                      false,
                      const Color(colorPrimary),
                    );
                context.read<ProfileBloc>().add(DeleteUserImageEvent());
              },
              child: const Text('Remove picture').tr(),
            ),
          CupertinoActionSheetAction(
            child: const Text('Choose from gallery').tr(),
            onPressed: () async {
              Navigator.pop(actionSheetContext);
              context.read<ProfileBloc>().add(ChooseImageFromGalleryEvent());
            },
          ),
          CupertinoActionSheetAction(
            child: const Text('Take a picture').tr(),
            onPressed: () async {
              Navigator.pop(actionSheetContext);
              context.read<ProfileBloc>().add(CaptureImageByCameraEvent());
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel').tr(),
          onPressed: () {
            Navigator.pop(actionSheetContext);
          },
        ),
      ),
    );
  }
}

class ProfileStatsWidget extends StatelessWidget {
  final String title;
  final int count;
  final InstagramUser profileUser;
  final String currentUserID;
  final ScreenType? screenType;

  const ProfileStatsWidget({
    super.key,
    required this.title,
    required this.count,
    required this.profileUser,
    required this.screenType,
    required this.currentUserID,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: title == 'Posts'.tr()
          ? null
          : () => push(
              context,
              DisplayUsersWrapperWidget(
                viewerID: currentUserID,
                profileUser: profileUser,
                screenType: screenType!,
              )),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: [
            TextSpan(
              text: '$count\n',
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isDarkMode(context)
                      ? Colors.grey.shade50
                      : Colors.grey.shade900),
            ),
            TextSpan(
              text: title,
              style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode(context)
                      ? Colors.grey.shade50
                      : Colors.grey.shade900),
            ),
          ],
        ),
      ),
    );
  }
}
