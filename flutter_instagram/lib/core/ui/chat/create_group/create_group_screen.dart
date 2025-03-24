import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/channel_data_model.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/core/ui/chat/api/friends_data_factory.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/ui/chat/api/chat_api_manager.dart';
import 'package:instaflutter/core/ui/chat/create_group/create_group_bloc.dart';
import 'package:instaflutter/core/ui/chat/chat/chat_screen.dart';
import 'package:instaflutter/core/ui/chat/group_name_dialog/group_name_dialog.dart';

class CreateGroupWrapperWidget extends StatelessWidget {
  final User currentUser;
  final Color colorPrimary;
  final Color colorAccent;

  const CreateGroupWrapperWidget({
    super.key,
    required this.currentUser,
    required this.colorPrimary,
    required this.colorAccent,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CreateGroupBloc(
        chatRepository: chatApiManager,
        currentUser: currentUser,
      ),
      child: CreateGroupScreen(
        currentUser: currentUser,
        colorPrimary: colorPrimary,
        colorAccent: colorAccent,
      ),
    );
  }
}

class CreateGroupScreen extends StatefulWidget {
  final User currentUser;
  final Color colorPrimary;
  final Color colorAccent;

  const CreateGroupScreen({
    super.key,
    required this.currentUser,
    required this.colorPrimary,
    required this.colorAccent,
  });

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  List<User> _selectedUsers = [];
  final TextEditingController _searchController = TextEditingController();
  String userQuery = '';

  late final PagingController<int, User> _friendsController;

  // Completers map so fetchPage can await the BLoC response.
  final Map<int, Completer<List<User>>> _pendingFetchCompleters = {};

  bool isFirstFriendsPage = true;
  FriendsDataFactory friendsDataFactory = FriendsDataFactory();
  int pageSize = pageSizeLimit;

  @override
  void initState() {
    super.initState();

    // new controller using getNextPageKey & fetchPage
    _friendsController = PagingController<int, User>(
      getNextPageKey: (PagingState<int, User> state) {
        // ensures first pageKey is -1 to preserve previous behavior
        final last = state.keys?.last ?? -2; // -2 + 1 => -1
        return last + 1;
      },
      fetchPage: (int pageKey) {
        final completer = Completer<List<User>>();
        _pendingFetchCompleters[pageKey] = completer;

        // keep old behavior: first page uses pageKey, subsequent pages use pageKey + 1
        final pageToRequest = isFirstFriendsPage ? pageKey : pageKey + 1;
        if (isFirstFriendsPage) isFirstFriendsPage = false;

        context.read<CreateGroupBloc>().add(
          FetchFriendsPageEvent(page: pageToRequest, size: pageSize),
        );

        return completer.future;
      },
    );

    // listen to search field changes (existing logic used in original)
    _searchController.addListener(() {
      final q = _searchController.text;
      context.read<CreateGroupBloc>().add(
        SearchFriendsEvent(
          query: q,
          friends: friendsDataFactory.getAllFriends(),
        ),
      );
    });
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

    _friendsController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreateGroupBloc, CreateGroupState>(
      listener: (context, state) {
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
        } else if (state is NewFriendsPageState) {
          final isLastPage = state.newPage.length < pageSize;

          // If a completer exists for the oldPageKey, complete it (normal flow)
          final completer = _pendingFetchCompleters.remove(state.oldPageKey);
          if (completer != null && !completer.isCompleted) {
            completer.complete(state.newPage);
          } else {
            // No pending completer — append manually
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
        } else if (state is SearchUsersResultState) {
          if (_searchController.text.isNotEmpty) {
            // Show search results as a single page
            _friendsController.value = _friendsController.value.copyWith(
              pages: [state.friendsQueryResult],
              keys: null,
              hasNextPage: false,
              error: null,
              isLoading: false,
            );
          } else {
            final all = friendsDataFactory.getAllFriends();
            _friendsController.value = _friendsController.value.copyWith(
              pages: [all],
              keys: null,
              hasNextPage: _friendsController.hasNextPage,
              error: null,
              isLoading: false,
            );
          }
        } else if (state is FriendsPageErrorState) {
          // complete any pending completers with error so fetchPage futures don't hang
          if (_pendingFetchCompleters.isNotEmpty) {
            for (final c in _pendingFetchCompleters.values) {
              if (!c.isCompleted) {
                c.completeError(state.error ?? Exception('Unknown error'));
              }
            }
            _pendingFetchCompleters.clear();
          }

          _friendsController.value = _friendsController.value.copyWith(
            error: state.error,
            isLoading: false,
          );
        } else if (state is UserSelectedState) {
          _selectedUsers = state.selectedUsers;
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle.light,
          title: Text(
            'Choose People',
            style: TextStyle(
              color: isDarkMode(context) ? Colors.grey.shade200 : Colors.white,
            ),
          ).tr(),
          actionsIconTheme: IconThemeData(
            color: isDarkMode(context) ? Colors.grey.shade200 : Colors.white,
          ),
          actions: [
            if (_selectedUsers.length > 1)
              BlocBuilder<CreateGroupBloc, CreateGroupState>(
                builder: (context, state) {
                  return InkWell(
                    onTap: () async {
                      ChannelDataModel? channel = await showDialog(
                        context: context,
                        builder: (context) {
                          return GroupNameDialog(
                            selectedUsers: _selectedUsers,
                            currentUser: widget.currentUser,
                            colorPrimary: widget.colorPrimary,
                            colorAccent: widget.colorAccent,
                          );
                        },
                      );
                      if (channel != null) {
                        if (!mounted) return;
                        pushReplacement(
                          (!mounted) ? context : context,
                          ChatWrapperWidget(
                            channelDataModel: channel,
                            currentUser: widget.currentUser,
                            colorPrimary: widget.colorPrimary,
                            colorAccent: widget.colorAccent,
                          ),
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: Text(
                          'Create',
                          style: TextStyle(
                            color: isDarkMode(context)
                                ? Colors.grey.shade200
                                : Colors.white,
                          ),
                        ).tr(),
                      ),
                    ),
                  );
                },
              ),
          ],
          iconTheme: IconThemeData(
            color: isDarkMode(context) ? Colors.grey.shade200 : Colors.white,
          ),
          backgroundColor: widget.colorPrimary,
        ),
        body: GestureDetector(
          onTap: () {
            final FocusScopeNode currentScope = FocusScope.of(context);
            if (!currentScope.hasPrimaryFocus && currentScope.hasFocus) {
              FocusManager.instance.primaryFocus!.unfocus();
            }
          },
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                child: TextField(
                  controller: _searchController,
                  onChanged: (query) {
                    // we already listen to controller; keep this too to preserve behavior
                    context.read<CreateGroupBloc>().add(
                      SearchFriendsEvent(
                        query: query,
                        friends: friendsDataFactory.getAllFriends(),
                      ),
                    );
                  },
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.search,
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
                    hintText: 'Search Users'.tr(),
                    suffixIcon: IconButton(
                      iconSize: 20,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        final FocusScopeNode currentScope = FocusScope.of(
                          context,
                        );
                        if (!currentScope.hasPrimaryFocus &&
                            currentScope.hasFocus) {
                          FocusManager.instance.primaryFocus!.unfocus();
                        }
                        _searchController.clear();
                        context.read<CreateGroupBloc>().add(
                          SearchFriendsEvent(
                            query: '',
                            friends: friendsDataFactory.getAllFriends(),
                          ),
                        );
                      },
                    ),
                    prefixIcon: const Icon(Icons.search, size: 20),
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    _searchController.text = '';
                    final FocusScopeNode currentScope = FocusScope.of(context);
                    if (!currentScope.hasPrimaryFocus &&
                        currentScope.hasFocus) {
                      FocusManager.instance.primaryFocus!.unfocus();
                    }
                    isFirstFriendsPage = true;
                    _friendsController.refresh();
                  },
                  child: PagingListener<int, User>(
                    controller: _friendsController,
                    builder: (context, pagingState, fetchNextPage) {
                      return PagedListView<int, User>.separated(
                        state: pagingState,
                        fetchNextPage: fetchNextPage,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        builderDelegate: PagedChildBuilderDelegate<User>(
                          invisibleItemsThreshold: 5,
                          noItemsFoundIndicatorBuilder: (_) => Center(
                            child: const Text(
                              'No Users found.',
                              style: TextStyle(fontSize: 18),
                            ).tr(),
                          ),
                          firstPageProgressIndicatorBuilder: (_) =>
                              const Center(
                                child: CircularProgressIndicator.adaptive(),
                              ),
                          itemBuilder: (context, user, index) =>
                              buildUserTile(user),
                        ),
                        separatorBuilder: (context, index) => const Divider(),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildUserTile(User user) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: ListTile(
        onTap: () {
          if (!user.selected) {
            user.selected = true;
            context.read<CreateGroupBloc>().add(UserSelectedEvent(user: user));
          } else {
            user.selected = false;
            context.read<CreateGroupBloc>().add(UserRemovedEvent(user: user));
          }
        },
        leading: displayCircleImage(user.profilePictureURL, 55, false),
        title: Text(
          user.fullName(),
          style: TextStyle(
            color: isDarkMode(context) ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        trailing: user.selected
            ? Icon(
                Icons.check_circle,
                color: isDarkMode(context) ? Colors.white : Colors.black,
              )
            : const SizedBox(width: 0, height: 0),
      ),
    );
  }
}
