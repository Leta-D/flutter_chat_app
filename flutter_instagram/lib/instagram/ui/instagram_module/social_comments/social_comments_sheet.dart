import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/core/utils/social_comments/api/comments_api_manager.dart';
import 'package:instaflutter/core/utils/social_comments/comments/comments_bloc.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/instagram_module/social_comments/list_comments_widget.dart';

class SocialCommentsSheet extends StatefulWidget {
  final String postID;
  final InstagramUser currentUser;
  final VoidCallback newCommentAddedCallback;

  const SocialCommentsSheet({
    super.key,
    required this.postID,
    required this.currentUser,
    required this.newCommentAddedCallback,
  });

  @override
  State<SocialCommentsSheet> createState() => _SocialCommentsSheetState();
}

class _SocialCommentsSheetState extends State<SocialCommentsSheet> {
  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      maxChildSize: .8,
      initialChildSize: .8,
      minChildSize: .4,
      expand: false,
      builder: (context, controller) => BlocProvider(
        create: (context) => CommentsBloc(
          postID: widget.postID,
          currentUser: widget.currentUser,
          commentsRepository: commentsApiManager,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: isDarkMode(context) ? Colors.grey[850] : Colors.grey.shade50,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: ListCommentsWidget(
            newCommentAddedCallback: widget.newCommentAddedCallback,
            currentUser: widget.currentUser,
          ),
        ),
      ),
    );
  }
}
