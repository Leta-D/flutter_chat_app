import 'package:bloc/bloc.dart';
import 'package:instaflutter/core/model/channel_data_model.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/core/ui/chat/api/chat_repository.dart';

part 'group_name_event.dart';

part 'group_name_state.dart';

class GroupNameBloc extends Bloc<GroupNameEvent, GroupNameState> {
  ChatRepository chatRepository;

  GroupNameBloc({required this.chatRepository}) : super(GroupNameInitial()) {
    on<UpdateGroupNameEvent>((event, emit) async {
      await chatRepository.updateGroup(
          channelDataModel: event.channelDataModel,
          currentUser: event.currentUser);
      emit(GroupNameUpdatedState(channelDataModel: event.channelDataModel));
    });

    on<CreateNewGroupEvent>((event, emit) async {
      await chatRepository.createChannel(
        channelDataModel: event.channelDataModel,
        currentUser: event.currentUser,
      );
      emit(GroupCreatedState(
          groupChatConversationModel: event.channelDataModel));
    });
  }
}
