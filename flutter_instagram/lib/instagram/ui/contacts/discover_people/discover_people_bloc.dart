import 'package:bloc/bloc.dart';
import 'package:instaflutter/core/model/channel_data_model.dart';
import 'package:instaflutter/core/model/contact_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/ui/chat/api/chat_repository.dart';
import 'package:instaflutter/instagram/ui/contacts/api/contacts_repository.dart';

part 'discover_people_event.dart';

part 'discover_people_state.dart';

class DiscoverPeopleBloc
    extends Bloc<DiscoverPeopleEvent, DiscoverPeopleState> {
  final InstagramUser currentUser;
  final ContactsRepository contactsRepository;
  final ChatRepository chatRepository;

  DiscoverPeopleBloc({
    required this.currentUser,
    required this.contactsRepository,
    required this.chatRepository,
  }) : super(DiscoverPeopleInitial()) {
    on<SearchContactsEvent>((event, emit) async {
      emit(LoadingSearchResultState());
      List<ContactModel> contacts = await contactsRepository.searchContacts(
          userID: currentUser.userID,
          query: event.query,
          page: event.page,
          size: event.size);
      emit(SearchContactsResultState(contactsQueryResult: contacts));
    });

    on<ContactTapEvent>((event, emit) async {
      String channelID;
      if (event.contact.user.userID.compareTo(currentUser.userID) < 0) {
        channelID = event.contact.user.userID + currentUser.userID;
      } else {
        channelID = currentUser.userID + event.contact.user.userID;
      }
      ChannelDataModel conversationModel = await chatRepository.getChannelById(
          channelID, [event.contact.user], currentUser.userID);
      emit(ContactTapState(channelDataModel: conversationModel));
    });

    on<ContactButtonClickEvent>((event, emit) {
      switch (event.contact.type) {
        case ContactType.friend:
          break;
        case ContactType.pending:
          contactsRepository.unfriendUser(
              currentUser: currentUser, otherUser: event.contact.user);
          event.contact.type = ContactType.unknown;
          emit(FriendRequestCanceledState(contactModel: event.contact));
          break;
        case ContactType.accept:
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
    on<ToggleSearchEvent>(
        (event, emit) => emit(ToggleSearchState(searching: event.searching)));
  }
}
