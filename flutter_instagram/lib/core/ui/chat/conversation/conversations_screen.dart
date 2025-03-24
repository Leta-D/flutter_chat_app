import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/chat_feed_model.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/core/ui/chat/api/chat_api_manager.dart';
import 'package:instaflutter/core/ui/chat/api/conversations_data_factory.dart';
import 'package:instaflutter/core/ui/chat/api/friends_data_factory.dart';
import 'package:instaflutter/core/ui/chat/chat/chat_screen.dart';
import 'package:instaflutter/core/ui/chat/conversation/conversation_bloc.dart';
import 'package:instaflutter/core/ui/chat/friend_widget.dart';
import 'package:instaflutter/core/ui/chat/group_conversation_tile.dart';
import 'package:instaflutter/core/ui/chat/private_conversation_tile.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';

class ConversationsWrapperWidget extends StatelessWidget {
  const ConversationsWrapperWidget({super.key, required this.user});
  final InstagramUser user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ConversationsBloc(chatRepository: chatApiManager, currentUser: user),
      child: ConversationsScreen(user: user),
    );
  }
}

class ConversationsScreen extends StatefulWidget {
  final InstagramUser user;

  const ConversationsScreen({super.key, required this.user});

  @override
  State createState() {
    return _ConversationsState();
  }
}

class _ConversationsState extends State<ConversationsScreen> {
  late InstagramUser user;
  final TextEditingController _searchController = TextEditingController();

  late final PagingController<int, User> _friendsController;
  late final PagingController<int, ChatFeedModel> _conversationsController;

  // pending completers for each controller keyed by pageKey
  final Map<int, Completer<List<User>>> _pendingFriendsCompleters = {};
  final Map<int, Completer<List<ChatFeedModel>>>
  _pendingConversationsCompleters = {};

  bool isFirstFriendsPage = true, isFirstConversationsPage = true;
  FriendsDataFactory friendsDataFactory = FriendsDataFactory();
  ConversationsDataFactory conversationsDataFactory =
      ConversationsDataFactory();
  int pageSize = pageSizeLimit;

  @override
  void initState() {
    super.initState();
    user = widget.user;

    _friendsController = PagingController<int, User>(
      getNextPageKey: (PagingState<int, User> state) {
        final last = state.keys?.last ?? -2; // -2 + 1 => -1 first page
        return last + 1;
      },
      fetchPage: (int pageKey) {
        final completer = Completer<List<User>>();
        _pendingFriendsCompleters[pageKey] = completer;

        final pageToRequest = isFirstFriendsPage ? pageKey : pageKey + 1;
        if (isFirstFriendsPage) isFirstFriendsPage = false;

        context.read<ConversationsBloc>().add(
          FetchFriendsPageEvent(page: pageToRequest, size: pageSize),
        );

        return completer.future;
      },
    );

    _conversationsController = PagingController<int, ChatFeedModel>(
      getNextPageKey: (PagingState<int, ChatFeedModel> state) {
        final last = state.keys?.last ?? -2;
        return last + 1;
      },
      fetchPage: (int pageKey) {
        final completer = Completer<List<ChatFeedModel>>();
        _pendingConversationsCompleters[pageKey] = completer;

        final pageToRequest = isFirstConversationsPage ? pageKey : pageKey + 1;
        if (isFirstConversationsPage) isFirstConversationsPage = false;

        context.read<ConversationsBloc>().add(
          FetchConversationsPageEvent(page: pageToRequest, size: pageSize),
        );

        return completer.future;
      },
    );

    // Optionally clear search on init or add listeners as needed.
  }

  @override
  void dispose() {
    // Ensure completers are completed so no futures hang
    for (final c in _pendingFriendsCompleters.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('Disposed before completion'));
      }
    }
    _pendingFriendsCompleters.clear();

    for (final c in _pendingConversationsCompleters.values) {
      if (!c.isCompleted) {
        c.completeError(StateError('Disposed before completion'));
      }
    }
    _pendingConversationsCompleters.clear();

    _searchController.dispose();
    _friendsController.dispose();
    _conversationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConversationsBloc, ConversationsState>(
      listener: (context, state) {
        // FRIENDS: live update
        if (state is UpdateLiveFriendsState) {
          friendsDataFactory.newLiveFriends = state.liveFriends;
          if (_searchController.text.isEmpty) {
            final all = friendsDataFactory.getAllFriends();
            _friendsController.value = _friendsController.value.copyWith(
              pages: [all],
              keys: null,
              hasNextPage: _friendsController.hasNextPage,
              error: null,
              isLoading: false,
            );
          }

          // CONVERSATIONS: live update
        } else if (state is UpdateLiveConversationsState) {
          conversationsDataFactory.newLiveConversations =
              state.liveConversations;
          if (_searchController.text.isEmpty) {
            final all = conversationsDataFactory.getAllConversations();
            _conversationsController.value = _conversationsController.value
                .copyWith(
                  pages: [all],
                  keys: null,
                  hasNextPage: _conversationsController.hasNextPage,
                  error: null,
                  isLoading: false,
                );
          }

          // NEW FRIENDS PAGE
        } else if (state is NewFriendsPageState) {
          final isLastPage = state.newPage.length < pageSize;

          final completer = _pendingFriendsCompleters.remove(state.oldPageKey);
          if (completer != null && !completer.isCompleted) {
            completer.complete(state.newPage);
          } else {
            // Append manually
            final newPages = [...?_friendsController.pages, state.newPage];
            final newKeys = [...?_friendsController.keys, state.oldPageKey];
            _friendsController.value = _friendsController.value.copyWith(
              pages: newPages,
              keys: newKeys,
              hasNextPage: !isLastPage,
              error: null,
              isLoading: false,
            );
          }
          friendsDataFactory.appendHistoricalFriends(state.newPage);

          // NEW CONVERSATIONS PAGE
        } else if (state is NewConversationsPageState) {
          final isLastPage = state.newPage.length < pageSize;

          final completer = _pendingConversationsCompleters.remove(
            state.oldPageKey,
          );
          if (completer != null && !completer.isCompleted) {
            completer.complete(state.newPage);
          } else {
            final newPages = [
              ...?_conversationsController.pages,
              state.newPage,
            ];
            final newKeys = [
              ...?_conversationsController.keys,
              state.oldPageKey,
            ];
            _conversationsController.value = _conversationsController.value
                .copyWith(
                  pages: newPages,
                  keys: newKeys,
                  hasNextPage: !isLastPage,
                  error: null,
                  isLoading: false,
                );
          }
          conversationsDataFactory.appendHistoricalConversations(state.newPage);

          // SEARCH RESULTS
        } else if (state is SearchConversationResultState) {
          if (_searchController.text.isNotEmpty) {
            _friendsController.value = _friendsController.value.copyWith(
              pages: [state.friendsQueryResult],
              keys: null,
              hasNextPage: false,
              error: null,
              isLoading: false,
            );
            _conversationsController.value = _conversationsController.value
                .copyWith(
                  pages: [state.conversationsQueryResult],
                  keys: null,
                  hasNextPage: false,
                  error: null,
                  isLoading: false,
                );
          } else {
            final allFriends = friendsDataFactory.getAllFriends();
            final allConvos = conversationsDataFactory.getAllConversations();
            _friendsController.value = _friendsController.value.copyWith(
              pages: [allFriends],
              keys: null,
              hasNextPage: _friendsController.hasNextPage,
              error: null,
              isLoading: false,
            );
            _conversationsController.value = _conversationsController.value
                .copyWith(
                  pages: [allConvos],
                  keys: null,
                  hasNextPage: _conversationsController.hasNextPage,
                  error: null,
                  isLoading: false,
                );
          }

          // ERRORS
        } else if (state is FriendsPageErrorState) {
          // complete pending friends fetches with error
          if (_pendingFriendsCompleters.isNotEmpty) {
            for (final c in _pendingFriendsCompleters.values) {
              if (!c.isCompleted) {
                c.completeError(state.error ?? Exception('Unknown error'));
              }
            }
            _pendingFriendsCompleters.clear();
          }
          _friendsController.value = _friendsController.value.copyWith(
            error: state.error,
            isLoading: false,
          );
        } else if (state is ConversationsPageErrorState) {
          if (_pendingConversationsCompleters.isNotEmpty) {
            for (final c in _pendingConversationsCompleters.values) {
              if (!c.isCompleted) {
                c.completeError(state.error ?? Exception('Unknown error'));
              }
            }
            _pendingConversationsCompleters.clear();
          }
          _conversationsController.value = _conversationsController.value
              .copyWith(error: state.error, isLoading: false);
        } else if (state is FriendTapState) {
          push(
            context,
            ChatWrapperWidget(
              channelDataModel: state.channelDataModel,
              currentUser: user,
              colorAccent: const Color(colorAccent),
              colorPrimary: const Color(colorPrimary),
            ),
          );
        }
      },
      builder: (context, state) {
        return GestureDetector(
          onTap: () {
            final FocusScopeNode currentScope = FocusScope.of(context);
            if (!currentScope.hasPrimaryFocus && currentScope.hasFocus) {
              FocusManager.instance.primaryFocus?.unfocus();
            }
          },
          child: RefreshIndicator(
            onRefresh: () async {
              _searchController.text = '';
              final FocusScopeNode currentScope = FocusScope.of(context);
              if (!currentScope.hasPrimaryFocus && currentScope.hasFocus) {
                FocusManager.instance.primaryFocus!.unfocus();
              }
              isFirstFriendsPage = true;
              isFirstConversationsPage = true;
              _friendsController.refresh();
              _conversationsController.refresh();
            },
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 8,
                      right: 8,
                      top: 8,
                      bottom: 4,
                    ),
                    child: TextField(
                      onChanged: (query) {
                        context.read<ConversationsBloc>().add(
                          SearchConversationsEvent(
                            query: query,
                            conversations: conversationsDataFactory
                                .getAllConversations(),
                            friends: friendsDataFactory.getAllFriends(),
                          ),
                        );
                      },
                      textAlignVertical: TextAlignVertical.center,
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.all(0),
                        isDense: true,
                        fillColor: isDarkMode(context)
                            ? Colors.grey[700]
                            : Colors.grey[200],
                        filled: true,
                        focusedBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(360)),
                          borderSide: BorderSide(style: BorderStyle.none),
                        ),
                        enabledBorder: const OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(360)),
                          borderSide: BorderSide(style: BorderStyle.none),
                        ),
                        hintText: 'Search for friends'.tr(),
                        hintStyle: TextStyle(
                          color: Theme.of(context).hintColor,
                        ),
                        suffixIcon: IconButton(
                          focusColor: isDarkMode(context)
                              ? Colors.white
                              : Colors.black,
                          iconSize: 20,
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            final FocusScopeNode currentScope = FocusScope.of(
                              context,
                            );
                            if (!currentScope.hasPrimaryFocus &&
                                currentScope.hasFocus) {
                              FocusManager.instance.primaryFocus?.unfocus();
                            }
                            _searchController.clear();
                            context.read<ConversationsBloc>().add(
                              SearchConversationsEvent(
                                query: '',
                                conversations: conversationsDataFactory
                                    .getAllConversations(),
                                friends: friendsDataFactory.getAllFriends(),
                              ),
                            );
                          },
                        ),
                        prefixIcon: const Icon(Icons.search, size: 20),
                      ),
                    ),
                  ),
                ),

                // Friends horizontal list (wrap with PagingListener)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: (_friendsController.items?.isNotEmpty ?? false)
                        ? 100
                        : 0,
                    child: PagingListener<int, User>(
                      controller: _friendsController,
                      builder: (context, pagingState, fetchNextPage) {
                        return PagedListView<int, User>(
                          state: pagingState,
                          fetchNextPage: fetchNextPage,
                          scrollDirection: Axis.horizontal,
                          builderDelegate: PagedChildBuilderDelegate<User>(
                            invisibleItemsThreshold: 5,
                            noItemsFoundIndicatorBuilder: (_) =>
                                const SizedBox(),
                            firstPageProgressIndicatorBuilder: (_) =>
                                const Center(
                                  child: CircularProgressIndicator.adaptive(),
                                ),
                            itemBuilder: (context, friend, index) =>
                                GestureDetector(
                                  onTap: () => context
                                      .read<ConversationsBloc>()
                                      .add(FriendTapEvent(friend: friend)),
                                  child: FriendWidget(friend: friend),
                                ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Conversations sliver list
                PagingListener<int, ChatFeedModel>(
                  controller: _conversationsController,
                  builder: (context, pagingState, fetchNextPage) {
                    return PagedSliverList<int, ChatFeedModel>.separated(
                      state: pagingState,
                      fetchNextPage: fetchNextPage,
                      builderDelegate: PagedChildBuilderDelegate<ChatFeedModel>(
                        animateTransitions: true,
                        invisibleItemsThreshold: 5,
                        noItemsFoundIndicatorBuilder: (context) => Center(
                          child: const Text(
                            'No Conversations Found.',
                            style: TextStyle(fontSize: 18),
                          ).tr(),
                        ),
                        firstPageProgressIndicatorBuilder: (context) =>
                            const Center(
                              child: CircularProgressIndicator.adaptive(),
                            ),
                        itemBuilder: (context, conversation, index) =>
                            _buildConversationRow(conversation),
                      ),
                      separatorBuilder: (context, index) => const Divider(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConversationRow(ChatFeedModel chatFeedModel) {
    String user1Image = '';
    String user2Image = '';
    if (chatFeedModel.participants.length >= 2) {
      user1Image = chatFeedModel.participants.first.profilePictureURL;
      user2Image = chatFeedModel.participants.elementAt(1).profilePictureURL;
    }
    if (chatFeedModel.isGroupChat) {
      return GroupConversationTile(
        colorAccent: const Color(colorAccent),
        colorPrimary: const Color(colorPrimary),
        currentUser: user,
        chatFeedModel: chatFeedModel,
        membersImages: [user1Image, user2Image],
      );
    } else {
      return PrivateConversationTile(
        colorAccent: const Color(colorAccent),
        colorPrimary: const Color(colorPrimary),
        currentUser: user,
        chatFeedModel: chatFeedModel,
      );
    }
  }
}
