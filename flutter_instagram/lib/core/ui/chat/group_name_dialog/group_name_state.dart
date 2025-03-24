part of 'group_name_bloc.dart';

abstract class GroupNameState {}

class GroupNameInitial extends GroupNameState {}

class GroupNameUpdatedState extends GroupNameState {
  ChannelDataModel channelDataModel;

  GroupNameUpdatedState({required this.channelDataModel});
}

class GroupCreatedState extends GroupNameState {
  ChannelDataModel groupChatConversationModel;

  GroupCreatedState({required this.groupChatConversationModel});
}
