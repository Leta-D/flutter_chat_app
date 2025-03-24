// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/core/model/channel_data_model.dart';
import 'package:instaflutter/core/model/contact_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/ui/chat/api/chat_repository.dart';
import 'package:instaflutter/instagram/ui/contacts/api/contacts_repository.dart';

part 'contacts_event.dart';

part 'contacts_state.dart';

class ContactsBloc extends Bloc<ContactsEvent, ContactsState> {
  final ContactsRepository contactsRepository;
  final ChatRepository chatRepository;
  final InstagramUser currentUser;
  StreamSubscription? friendshipStreamSub;

  ContactsBloc({
    required this.contactsRepository,
    required this.chatRepository,
    required this.currentUser,
  }) : super(ContactsInitial()) {
    on<FetchContactsPageEvent>((event, emit) async {
      try {
        if (event.page == -1) {
          friendshipStreamSub = contactsRepository
              .listenToFriendships(currentUserID: currentUser.userID)
              .listen((listOfLiveContacts) {
            updateLiveContacts(listOfLiveContacts);
          });
        } else {
          List<ContactModel> newContactsPage =
              await contactsRepository.fetchFriendships(
                  currentUserID: currentUser.userID,
                  page: event.page,
                  size: event.size);
          emit(NewContactsPageState(
              newPage: newContactsPage, oldPageKey: event.page));
        }
      } catch (e, s) {
        debugPrint('ContactsBloc.ContactsBloc $e $s');
        emit(PageErrorState(error: e));
      }
    });

    on<SearchContactsEvent>((event, emit) {
      if (event.query.isEmpty) {
        emit(SearchContactsResultState(contactsQueryResult: []));
      } else {
        List<ContactModel> contacts = [];
        for (var element in event.contacts) {
          if (element.user
              .fullName()
              .toLowerCase()
              .contains(event.query.toLowerCase())) {
            contacts.add(element);
          }
        }
        emit(SearchContactsResultState(contactsQueryResult: contacts));
      }
    });

    on<ContactTapEvent>((event, emit) async {
      String channelID;
      if (event.contact.user.userID.compareTo(currentUser.userID) < 0) {
        channelID = event.contact.user.userID + currentUser.userID;
      } else {
        channelID = currentUser.userID + event.contact.user.userID;
      }
      ChannelDataModel channelDataModel = await chatRepository.getChannelById(
          channelID, [event.contact.user], currentUser.userID);
      emit(ContactTapState(channelDataModel: channelDataModel));
    });

    on<ContactButtonClickEvent>((event, emit) {
      switch (event.contact.type) {
        case ContactType.friend:
          contactsRepository.unfriendUser(
              currentUser: currentUser, otherUser: event.contact.user);
          event.contact.type = ContactType.unknown;
          emit(FriendshipRemovedState(contactModel: event.contact));
          break;
        case ContactType.pending:
          contactsRepository.unfriendUser(
              currentUser: currentUser, otherUser: event.contact.user);
          event.contact.type = ContactType.unknown;
          emit(FriendRequestCanceledState(contactModel: event.contact));
          break;
        case ContactType.accept:
          contactsRepository.addUser(
              currentUser: currentUser,
              otherUser: event.contact.user,
              isSending: false);
          event.contact.type = ContactType.friend;
          emit(FriendRequestAcceptedState(contactModel: event.contact));
          break;
        case ContactType.blocked:
          break;
        case ContactType.unknown:
          contactsRepository.addUser(
              currentUser: currentUser,
              otherUser: event.contact.user,
              isSending: true);
          event.contact.type = ContactType.pending;
          emit(FriendRequestSentState(contactModel: event.contact));
          break;
      }
    });
  }

  updateLiveContacts(List<ContactModel> listOfLiveContacts) =>
      emit(UpdateLiveContactsState(liveContacts: listOfLiveContacts));

  @override
  Future<void> close() async {
    await friendshipStreamSub?.cancel();
    await contactsRepository.disposeContactsStream();
    return super.close();
  }
}
