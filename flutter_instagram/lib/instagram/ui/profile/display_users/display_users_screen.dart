import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/core/ui/chat/api/friends_data_factory.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/profile/api/profile_api_manager.dart';
import 'package:instaflutter/instagram/ui/profile/display_users/display_users_bloc.dart';

class DisplayUsersWrapperWidget extends StatelessWidget {
  final InstagramUser profileUser;
  final String viewerID;
  final ScreenType screenType;

  const DisplayUsersWrapperWidget({
    super.key,
    required this.profileUser,
    required this.viewerID,
    required this.screenType,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DisplayUsersBloc(
        profileUserID: profileUser.userID,
        currentUserID: viewerID,
        profileRepository: profileApiManager,
        type: screenType,
      ),
      child: DisplayUsersScreen(
        type: screenType,
        profileOwner: profileUser,
        viewerID: viewerID,
      ),
    );
  }
}

class DisplayUsersScreen extends StatefulWidget {
  final ScreenType type;
  final InstagramUser profileOwner;
  final String viewerID;

  const DisplayUsersScreen({
    super.key,
    required this.type,
    required this.profileOwner,
    required this.viewerID,
  });

  @override
  State<DisplayUsersScreen> createState() => _DisplayUsersScreenState();
}

class _DisplayUsersScreenState extends State<DisplayUsersScreen> {
  late final PagingController<int, User> _usersController;

  // Completers map so fetchPage can await the BLoC response.
  final Map<int, Completer<List<User>>> _pendingFetchCompleters = {};

  FriendsDataFactory friendsDataFactory = FriendsDataFactory();
  int pageSize = pageSizeLimit;

  @override
  void initState() {
    super.initState();

    _usersController = PagingController<int, User>(
      // We want the first page key to be -1 (same as your old firstPageKey: -1).
      getNextPageKey: (PagingState<int, User> state) {
        final last = state.keys?.last ?? -2; // -2 + 1 => -1 as first
        return last + 1;
      },
      fetchPage: (int pageKey) {
        final completer = Completer<List<User>>();
        _pendingFetchCompleters[pageKey] = completer;

        // Dispatch the BLoC event for this page.
        context.read<DisplayUsersBloc>().add(
          FetchUsersPageEvent(page: pageKey, size: pageSize),
        );

        return completer.future;
      },
    );
  }

  @override
  void dispose() {
    // Complete any remaining completers with error so futures don't hang.
    for (final c in _pendingFetchCompleters.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('Disposed before completion'));
      }
    }
    _pendingFetchCompleters.clear();
    _usersController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title =
        '${widget.viewerID == widget.profileOwner.userID ? 'Your ' : '${widget.profileOwner.firstName}\'s '} ${widget.type == ScreenType.inbound ? 'Followers' : 'Following'}';

    return Scaffold(
      appBar: AppBar(title: Text(title).tr()),
      body: BlocConsumer<DisplayUsersBloc, DisplayUsersState>(
        listener: (context, state) {
          if (state is NewUsersPageState) {
            final completer = _pendingFetchCompleters.remove(state.oldPageKey);
            final isLastPage = state.newPage.length < pageSize;

            if (completer != null && !completer.isCompleted) {
              completer.complete(state.newPage);
            } else {
              // No matching completer — update controller manually.
              _usersController.value = _usersController.value.copyWith(
                pages: [...?_usersController.pages, state.newPage],
                keys: [...?_usersController.keys, state.oldPageKey],
                hasNextPage: !isLastPage,
                error: null,
                isLoading: false,
              );
            }

            friendsDataFactory.appendHistoricalFriends(state.newPage);
          } else if (state is UsersPageErrorState) {
            // Complete any pending fetches with error.
            if (_pendingFetchCompleters.isNotEmpty) {
              for (final c in _pendingFetchCompleters.values) {
                if (!c.isCompleted) {
                  c.completeError(state.error ?? Exception('Unknown error'));
                }
              }
              _pendingFetchCompleters.clear();
            }

            // Update controller error so UI can show a retry UI if desired.
            _usersController.value = _usersController.value.copyWith(
              error: state.error,
              isLoading: false,
            );
          } else if (state is UpdateLiveUsersState) {
            // Replace flattened list with new live state.
            friendsDataFactory.newLiveFriends = state.liveUsers;
            final all = friendsDataFactory.getAllFriends();

            _usersController.value = _usersController.value.copyWith(
              pages: [all],
              keys: null,
              hasNextPage: _usersController.hasNextPage,
              error: null,
              isLoading: false,
            );
          }
        },
        builder: (context, state) {
          return PagingListener<int, User>(
            controller: _usersController,
            builder: (context, pagingState, fetchNextPage) {
              return RefreshIndicator(
                onRefresh: () async {
                  // Reset any logic you had for first page if needed (previous code used isFirstUsersPage)
                  // Refresh the controller to restart pagination.
                  _usersController.refresh();
                },
                child: PagedListView<int, User>.separated(
                  state: pagingState,
                  fetchNextPage: fetchNextPage,
                  separatorBuilder: (context, index) => const Divider(),
                  builderDelegate: PagedChildBuilderDelegate<User>(
                    invisibleItemsThreshold: 5,
                    noItemsFoundIndicatorBuilder: (_) => Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 120.0),
                        child: showEmptyState(
                          'No Users Found.'.tr(),
                          'All users will show up here once available.'.tr(),
                        ),
                      ),
                    ),
                    firstPageProgressIndicatorBuilder: (_) => const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                    itemBuilder: (context, user, index) => ListTile(
                      leading: displayCircleImage(
                        user.profilePictureURL,
                        40,
                        false,
                      ),
                      title: Text(user.fullName()),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
