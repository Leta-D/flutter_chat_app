import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/model/contact_model.dart';
import 'package:instaflutter/core/ui/chat/api/chat_api_manager.dart';
import 'package:instaflutter/core/ui/chat/chat/chat_screen.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/contacts/api/api_manager.dart';
import 'package:instaflutter/instagram/ui/contacts/discover_people/discover_people_bloc.dart';

class DiscoverPeopleScreenWrapper extends StatelessWidget {
  final InstagramUser user;

  const DiscoverPeopleScreenWrapper({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DiscoverPeopleBloc(
        currentUser: user,
        chatRepository: chatApiManager,
        contactsRepository: contactsApiManager,
      ),
      child: DiscoverPeopleScreen(user: user),
    );
  }
}

class DiscoverPeopleScreen extends StatefulWidget {
  final InstagramUser user;

  const DiscoverPeopleScreen({super.key, required this.user});

  @override
  State<DiscoverPeopleScreen> createState() => _DiscoverPeopleScreenState();
}

class _DiscoverPeopleScreenState extends State<DiscoverPeopleScreen> {
  late InstagramUser user;
  final TextEditingController _searchController = TextEditingController();
  List<ContactModel> _contacts = [];
  Timer? timer;

  String userQuery = '';

  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    user = widget.user;
    context.read<DiscoverPeopleBloc>().add(
      SearchContactsEvent(query: userQuery, page: 0, size: 100),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<DiscoverPeopleBloc, DiscoverPeopleState>(
        listener: (context, state) {
          if (state is FriendRequestCanceledState) {
            _contacts
                    .where(
                      (item) =>
                          item.user.userID == state.contactModel.user.userID,
                    )
                    .first
                    .type =
                ContactType.unknown;
          } else if (state is FriendRequestSentState) {
            _contacts
                    .where(
                      (user) =>
                          user.user.userID == state.contactModel.user.userID,
                    )
                    .first
                    .type =
                ContactType.pending;
          } else if (state is ContactTapState) {
            push(
              context,
              ChatWrapperWidget(
                channelDataModel: state.channelDataModel,
                currentUser: user,
                colorPrimary: const Color(colorPrimary),
                colorAccent: const Color(colorAccent),
              ),
            );
          }
        },
        child: Column(
          children: [
            BlocConsumer<DiscoverPeopleBloc, DiscoverPeopleState>(
              listener: (context, state) {
                if (state is ToggleSearchState) {
                  _isSearching = state.searching;
                }
              },
              buildWhen: (old, current) =>
                  current != old && current is ToggleSearchState,
              builder: (context, state) {
                return AppBar(
                  leading: _isSearching ? const BackButton() : null,
                  title: _isSearching
                      ? _buildSearchField()
                      : const Text('Search $appName').tr(),
                  actions: _buildActions(),
                );
              },
            ),
            Expanded(
              child: GestureDetector(
                onTap: () {
                  final FocusScopeNode currentScope = FocusScope.of(context);
                  if (!currentScope.hasPrimaryFocus && currentScope.hasFocus) {
                    FocusManager.instance.primaryFocus!.unfocus();
                  }
                },
                child: BlocBuilder<DiscoverPeopleBloc, DiscoverPeopleState>(
                  builder: (context, state) {
                    if (state is LoadingSearchResultState ||
                        state is DiscoverPeopleInitial) {
                      return const Center(
                        child: CircularProgressIndicator.adaptive(),
                      );
                    } else {
                      if (state is SearchContactsResultState) {
                        _contacts = state.contactsQueryResult;
                      }
                      return RefreshIndicator(
                        onRefresh: () async {
                          _searchController.text = '';
                          final FocusScopeNode currentScope = FocusScope.of(
                            context,
                          );
                          if (!currentScope.hasPrimaryFocus &&
                              currentScope.hasFocus) {
                            FocusManager.instance.primaryFocus!.unfocus();
                          }
                          userQuery = '';
                          context.read<DiscoverPeopleBloc>().add(
                            SearchContactsEvent(
                              query: userQuery,
                              page: 0,
                              size: 100,
                            ),
                          );
                        },
                        child: _contacts.isNotEmpty
                            ? ListView.separated(
                                keyboardDismissBehavior:
                                    ScrollViewKeyboardDismissBehavior.onDrag,
                                separatorBuilder: (context, index) =>
                                    const Divider(),
                                itemCount: _contacts.length,
                                shrinkWrap: true,
                                itemBuilder: (context, index) =>
                                    ContactTile(contactModel: _contacts[index]),
                              )
                            : Center(
                                child: const Text(
                                  'No Users found.',
                                  style: TextStyle(fontSize: 18),
                                ).tr(),
                              ),
                      );
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() => TextField(
    controller: _searchController,
    onChanged: (query) => onQueryChange(query),
    autofocus: true,
    textCapitalization: TextCapitalization.words,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.all(10),
      isDense: true,
      fillColor: isDarkMode(context) ? Colors.grey[700] : Colors.grey[200],
      filled: true,
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(360)),
        borderSide: BorderSide(style: BorderStyle.none),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(360)),
        borderSide: BorderSide(style: BorderStyle.none),
      ),
      hintText: 'Discover People'.tr(),
      hintStyle: TextStyle(color: Theme.of(context).hintColor),
    ),
  );

  List<Widget> _buildActions() {
    if (_isSearching) {
      return [
        IconButton(
          icon: const Icon(CupertinoIcons.clear),
          onPressed: () {
            if (_searchController.text.isEmpty) {
              Navigator.pop(context);
              return;
            }
            _clearSearchQuery();
          },
        ),
      ];
    }

    return [
      IconButton(
        icon: const Icon(CupertinoIcons.search),
        onPressed: _startSearch,
      ),
    ];
  }

  void _startSearch() {
    ModalRoute.of(
      context,
    )?.addLocalHistoryEntry(LocalHistoryEntry(onRemove: _stopSearching));
    context.read<DiscoverPeopleBloc>().add(ToggleSearchEvent(searching: true));
  }

  void _stopSearching() {
    _clearSearchQuery();
    context.read<DiscoverPeopleBloc>().add(ToggleSearchEvent(searching: false));
  }

  void _clearSearchQuery() {
    _searchController.clear();
    if (userQuery.isNotEmpty) {
      onQueryChange('');
    }
  }

  onQueryChange(String query) {
    userQuery = query;
    timer?.cancel();
    timer = Timer(const Duration(seconds: 1), () {
      context.read<DiscoverPeopleBloc>().add(
        SearchContactsEvent(query: userQuery, page: 0, size: 100),
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class ContactTile extends StatelessWidget {
  final ContactModel contactModel;

  const ContactTile({super.key, required this.contactModel});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => context.read<DiscoverPeopleBloc>().add(
        ContactTapEvent(contact: contactModel),
      ),
      leading: displayCircleImage(
        contactModel.user.profilePictureURL,
        55,
        false,
      ),
      title: Text(
        contactModel.user.fullName(),
        style: TextStyle(
          color: isDarkMode(context) ? Colors.white : Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
      trailing: TextButton(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: isDarkMode(context)
              ? Colors.grey.shade700
              : Colors.grey.shade200,
        ),
        onPressed: () => context.read<DiscoverPeopleBloc>().add(
          ContactButtonClickEvent(contact: contactModel),
        ),
        child: Text(
          _getStatusByType(contactModel.type).tr(),
          style: TextStyle(
            color: isDarkMode(context) ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _getStatusByType(ContactType type) {
    switch (type) {
      case ContactType.accept:
        return 'Follow Back';
      case ContactType.pending:
        return 'Unfollow';
      case ContactType.friend:
        return 'Unfollow';
      case ContactType.unknown:
        return 'Follow';
      case ContactType.blocked:
        return 'Unblock';
      default:
        return 'Follow';
    }
  }
}
