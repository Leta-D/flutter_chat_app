import 'package:flutter/material.dart';
import 'package:instaflutter/core/model/social_comment_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/ui/profile/profile/profile_screen.dart';

class CommentWidget extends StatelessWidget {
  final SocialCommentModel comment;
  final InstagramUser currentUser;

  const CommentWidget(
      {super.key, required this.comment, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => push(
                context,
                ProfileWrapperWidget(
                  currentUser: currentUser,
                  fromContainer: false,
                  profileID: comment.authorID,
                )),
            child:
                displayCircleImage(comment.author.profilePictureURL, 35, false),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(8),
                  color: isDarkMode(context)
                      ? Colors.black26
                      : Colors.grey.shade200),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    comment.author.fullName(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('${comment.commentText} '),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
