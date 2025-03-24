import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:instaflutter/constants.dart';
import 'package:instaflutter/core/model/contact_model.dart';
import 'package:instaflutter/core/ui/chat/api/chat_api_manager.dart';
import 'package:instaflutter/core/ui/chat/chat/chat_screen.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/contacts/api/api_manager.dart';
import 'package:instaflutter/instagram/ui/contacts/api/contacts_data_factory.dart';
import 'package:instaflutter/instagram/ui/contacts/contacts/contacts_bloc.dart';
import 'package:instaflutter/instagram/ui/contacts/discover_people/discover_people_screen.dart';
import 'package:instaflutter/instagram/ui/profile/profile/profile_screen.dart';

class ContactsScreenWrapper extends StatelessWidget {
  final InstagramUser user;

  const ContactsScreenWrapper({super.key, required this.user});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => ContactsBloc(
      contactsRepository: contactsApiManager,
      currentUser: user,
      chatRepository: chatApiManager,
    ),
    child: ContactsScreen(user: user),
  );
}

class ContactsScreen extends StatefulWidget {
  final InstagramUser user;

  const ContactsScreen({super.key, required this.user});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  ContactsDataFactory contactsDataFactory = ContactsDataFactory();
  late InstagramUser user;
  int pageSize = pageSizeLimit;
  bool isFirstPage = true;
  late final PagingController<int, ContactModel> _pagingController;
  // final _pagingController = PagingController<int, ContactModel>(
  //   firstPageKey: -1,
  //   invisibleItemsThreshold: 5,
  // );

  @override
  void initState() {
    super.initState();
    user = widget.user;
    _pagingController = PagingController<int, ContactModel>(
      fetchPage: (pageKey) {
        final completer = Completer<List<ContactModel>>();

        context.read<ContactsBloc>().add(
          FetchContactsPageEvent(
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
    // _pagingController.addPageRequestListener((pageKey) {
    //   context.read<ContactsBloc>().add(FetchContactsPageEvent(
    //       page: isFirstPage ? pageKey : pageKey + 1, size: pageSize));
    //   if (isFirstPage) {
    //     isFirstPage = false;
    //   }
    // });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContactsBloc, ContactsState>(
      listener: (context, state) {
        if (state is FriendshipRemovedState) {
          contactsDataFactory.filterContacts(state.contactModel.user.userID);
          // final updatedList = List.of(_pagingController.value.pages ?? [])
          _pagingController.value = _pagingController.value.filterItems(
            (item) => item.user.userID != state.contactModel.user.userID,
          );
          // _pagingController.itemList?.removeWhere(
          //     (item) => item.user.userID == state.contactModel.user.userID);
        } else if (state is FriendRequestCanceledState) {
          contactsDataFactory.filterContacts(state.contactModel.user.userID);
          _pagingController.value = _pagingController.value.filterItems(
            (item) => item.user.userID == state.contactModel.user.userID,
          );
        } else if (state is FriendRequestAcceptedState) {
          final id = state.contactModel.user.userID;
          contactsDataFactory.acceptContact(id);

          _pagingController.value = _pagingController.value.mapItems((item) {
            if (item.user.userID == id) {
              item.type = ContactType.friend;
            }
            return item;
          });
        } else if (state is UpdateLiveContactsState) {
          contactsDataFactory.newLiveContacts = state.liveContacts;
          final allContacts = contactsDataFactory.getAllContacts();
          _pagingController.value = PagingState<int, ContactModel>(
            pages: [allContacts],
          );
        } else if (state is NewContactsPageState) {
          final isLastPage = state.newPage.length < pageSize;

          final oldState = _pagingController.value;
          final oldPages = List<List<ContactModel>>.from(oldState.pages ?? []);

          final newIds = state.newPage.map((e) => e.user.userID).toSet();

          final cleanedPages = oldPages
              .map(
                (page) => page
                    .where((item) => !newIds.contains(item.user.userID))
                    .toList(),
              )
              .where((page) => page.isNotEmpty)
              .toList();

          final newPageFiltered = state.newPage
              .where(
                (e) => !cleanedPages.any(
                  (p) =>
                      p.any((oldItem) => oldItem.user.userID == e.user.userID),
                ),
              )
              .toList();

          final newPages = List<List<ContactModel>>.from(cleanedPages);
          if (newPageFiltered.isNotEmpty) {
            newPages.add(newPageFiltered);
          }

          final newKeys = List<int>.from(oldState.keys ?? []);
          newKeys.add(state.oldPageKey);

          _pagingController.value = oldState.copyWith(
            pages: newPages,
            keys: newKeys,
            hasNextPage: !isLastPage,
            isLoading: false,
            error: null,
          );

          contactsDataFactory.appendHistoricalContacts(state.newPage);
        } else if (state is PageErrorState) {
          _pagingController.value = _pagingController.value.copyWith(
            error: state.error,
            isLoading: false,
          );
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
      child: GestureDetector(
        onTap: () {
          final FocusScopeNode currentScope = FocusScope.of(context);
          if (!currentScope.hasPrimaryFocus && currentScope.hasFocus) {
            FocusManager.instance.primaryFocus!.unfocus();
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
              child: TextButton.icon(
                onPressed: () async {
                  await push(context, DiscoverPeopleScreenWrapper(user: user));
                  isFirstPage = true;
                  _pagingController.refresh();
                },
                style: TextButton.styleFrom(
                  backgroundColor: isDarkMode(context)
                      ? Colors.grey.shade700
                      : Colors.grey.shade200,
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(CupertinoIcons.search),
                label: Text('Search'.tr()),
              ),
            ),
            Expanded(
              child: BlocBuilder<ContactsBloc, ContactsState>(
                builder: (context, state) {
                  return RefreshIndicator(
                    onRefresh: () async {
                      final FocusScopeNode currentScope = FocusScope.of(
                        context,
                      );
                      if (!currentScope.hasPrimaryFocus &&
                          currentScope.hasFocus) {
                        FocusManager.instance.primaryFocus!.unfocus();
                      }
                      isFirstPage = true;
                      _pagingController.refresh();
                    },
                    child: PagingListener(
                      controller: _pagingController,
                      builder: (context, state, fetchNextPage) =>
                          PagedListView<int, ContactModel>.separated(
                            state: state,
                            fetchNextPage: fetchNextPage,
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            shrinkWrap: false,
                            builderDelegate:
                                PagedChildBuilderDelegate<ContactModel>(
                                  animateTransitions: true,
                                  invisibleItemsThreshold: 5,
                                  firstPageProgressIndicatorBuilder:
                                      (context) => const Center(
                                        child:
                                            CircularProgressIndicator.adaptive(),
                                      ),
                                  newPageProgressIndicatorBuilder: (context) =>
                                      const Center(
                                        child:
                                            CircularProgressIndicator.adaptive(),
                                      ),
                                  firstPageErrorIndicatorBuilder: (context) =>
                                      Center(
                                        child: const Text(
                                          'An error occurred, Please try again.',
                                          style: TextStyle(fontSize: 18),
                                        ).tr(),
                                      ),
                                  noItemsFoundIndicatorBuilder: (context) =>
                                      showEmptyState(
                                        'No Contacts Found.',
                                        'Start adding your friends now!'.tr(),
                                        isDarkMode: isDarkMode(context),
                                        buttonTitle: 'Add Friends'.tr(),
                                        action: () => push(
                                          context,
                                          DiscoverPeopleScreenWrapper(
                                            user: user,
                                          ),
                                        ),
                                        colorPrimary: const Color(colorPrimary),
                                      ),
                                  itemBuilder: (context, contact, index) =>
                                      ContactTile(
                                        contactModel: contact,
                                        currentUser: user,
                                      ),
                                ),
                            separatorBuilder: (context, index) =>
                                const Divider(),
                          ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }
}

class ContactTile extends StatelessWidget {
  final ContactModel contactModel;
  final InstagramUser currentUser;

  const ContactTile({
    super.key,
    required this.contactModel,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: () => context.read<ContactsBloc>().add(
        ContactTapEvent(contact: contactModel),
      ),
      leading: GestureDetector(
        onTap: () => push(
          context,
          ProfileWrapperWidget(
            currentUser: currentUser,
            profileID: contactModel.user.userID,
            fromContainer: false,
          ),
        ),
        child: displayCircleImage(
          contactModel.user.profilePictureURL,
          55,
          false,
        ),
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
        onPressed: () => context.read<ContactsBloc>().add(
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
