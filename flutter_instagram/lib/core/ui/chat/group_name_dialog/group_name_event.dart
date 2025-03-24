part of 'group_name_bloc.dart';

abstract class GroupNameEvent {}

class UpdateGroupNameEvent extends GroupNameEvent {
  ChannelDataModel channelDataModel;
  User currentUser;
  String channelID;

  UpdateGroupNameEvent({
    required this.channelDataModel,
    required this.channelID,
    required this.currentUser,
  });
}

class CreateNewGroupEvent extends GroupNameEvent {
  ChannelDataModel channelDataModel;
  User currentUser;

  CreateNewGroupEvent({
    required this.channelDataModel,
    required this.currentUser,
  });
}
