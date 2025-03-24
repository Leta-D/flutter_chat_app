import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/model/channel_data_model.dart';
import 'package:instaflutter/core/model/chat_feed_model.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/core/ui/chat/api/chat_api_manager.dart';
import 'package:instaflutter/core/ui/chat/group_name_dialog/group_name_bloc.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:uuid/uuid.dart';

class GroupNameDialog extends StatefulWidget {
  final ChannelDataModel? channelDataModel;
  final List<User> selectedUsers;
  final User currentUser;
  final Color colorPrimary;
  final Color colorAccent;

  const GroupNameDialog({
    super.key,
    this.channelDataModel,
    this.selectedUsers = const [],
    required this.currentUser,
    required this.colorPrimary,
    required this.colorAccent,
  });

  @override
  State<GroupNameDialog> createState() => _GroupNameDialogState();
}

class _GroupNameDialogState extends State<GroupNameDialog> {
  final TextEditingController _groupNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _groupNameController.text = widget.channelDataModel?.name ?? '';
  }

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GroupNameBloc(chatRepository: chatApiManager),
      child: Builder(
        builder: (context) {
          return BlocListener<GroupNameBloc, GroupNameState>(
            listener: (context, state) {
              context.read<LoadingCubit>().hideLoading();
              if (state is GroupNameUpdatedState) {
                Navigator.pop(context, state.channelDataModel);
              } else if (state is GroupCreatedState) {
                Navigator.pop(context, state.groupChatConversationModel);
              }
            },
            child: Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40)),
              elevation: 16,
              child: SizedBox(
                height: 200,
                width: 350,
                child: Padding(
                  padding: const EdgeInsets.only(
                      top: 40.0, left: 16, right: 16, bottom: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      TextField(
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.sentences,
                        controller: _groupNameController,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.0),
                              borderSide: BorderSide(
                                  color: widget.colorAccent, width: 2.0)),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(25.0)),
                          labelText: 'Group name'.tr(),
                        ),
                      ),
                      const Spacer(),
                      Wrap(
                        spacing: 30,
                        children: [
                          TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: widget.colorPrimary,
                                ),
                              ).tr()),
                          TextButton(
                              onPressed: () {
                                if (_groupNameController.text.isNotEmpty) {
                                  if (widget.channelDataModel != null) {
                                    //update group name
                                    if (widget.channelDataModel!.name !=
                                        _groupNameController.text) {
                                      widget.channelDataModel!.name =
                                          _groupNameController.text.trim();

                                      widget.channelDataModel!.lastMessageDate =
                                          Timestamp.now().seconds;

                                      context.read<LoadingCubit>().showLoading(
                                          context,
                                          'Renaming group, Please wait...'.tr(),
                                          false,
                                          widget.colorPrimary);
                                      context.read<GroupNameBloc>().add(
                                            UpdateGroupNameEvent(
                                              channelDataModel:
                                                  widget.channelDataModel!,
                                              channelID: widget
                                                  .channelDataModel!.channelID,
                                              currentUser: widget.currentUser,
                                            ),
                                          );
                                    } else {
                                      Navigator.pop(context);
                                    }
                                  } else {
                                    //create new group
                                    String channelID = const Uuid().v4();
                                    ChannelDataModel channelDataModel = ChannelDataModel(
                                        participants: [
                                          ...widget.selectedUsers,
                                          widget.currentUser
                                        ],
                                        creatorID: widget.currentUser.userID,
                                        channelID: channelID,
                                        id: channelID,
                                        name: _groupNameController.text.trim(),
                                        lastMessageDate:
                                            Timestamp.now().seconds,
                                        lastMessage:
                                            '${widget.currentUser.fullName()} created this group chat.',
                                        lastMessageSenderId:
                                            widget.currentUser.userID,
                                        participantProfilePictureURLs: widget
                                            .selectedUsers
                                            .map((e) =>
                                                ChatFeedParticipantProfilePictureURL(
                                                    participantId: e.userID,
                                                    profilePictureURL:
                                                        e.profilePictureURL))
                                            .toList());
                                    context.read<LoadingCubit>().showLoading(
                                        context,
                                        'Creating group, Please wait...'.tr(),
                                        false,
                                        widget.colorPrimary);
                                    context.read<GroupNameBloc>().add(
                                          CreateNewGroupEvent(
                                            channelDataModel: channelDataModel,
                                            currentUser: widget.currentUser,
                                          ),
                                        );
                                  }
                                }
                              },
                              child: Text(
                                widget.channelDataModel != null
                                    ? 'Rename'
                                    : 'Create',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: widget.colorPrimary,
                                ),
                              ).tr()),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
