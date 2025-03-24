// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/core/model/social_comment_model.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/core/utils/social_comments/api/comments_repository.dart';
part 'comments_event.dart';
part 'comments_state.dart';

class CommentsBloc extends Bloc<CommentsEvent, CommentsState> {
  final String postID;
  final CommentsRepository commentsRepository;
  final User currentUser;
  StreamSubscription? commentsStreamSub;
  List<SocialCommentModel> actualComments = [];

  CommentsBloc({
    required this.postID,
    required this.currentUser,
    required this.commentsRepository,
  }) : super(CommentsInitial()) {
    on<FetchCommentsPageEvent>((event, emit) async {
      try {
        if (event.page == -1) {
          commentsStreamSub = commentsRepository
              .listenToComments(postID: postID)
              .listen((listOfLiveComments) {
            updateLiveComments(listOfLiveComments);
          });
        } else {
          List<SocialCommentModel> newCommentsPage =
              await commentsRepository.fetchComments(
                  postID: postID, page: event.page, size: event.size);
          emit(NewCommentsPageState(
              newPage: newCommentsPage, oldPageKey: event.page));
        }
      } catch (e, s) {
        debugPrint('CommentsBloc.CommentsBloc $e $s');
        emit(CommentsPageErrorState(error: e));
      }
    });

    on<AddNewComment>((event, emit) async {
      actualComments.insert(
          0,
          SocialCommentModel(
            commentText: event.commentText,
            author: currentUser,
            authorID: currentUser.userID,
            postID: postID,
          ));
      updateLiveComments(actualComments);
      await commentsRepository.addComment(
        postID: postID,
        authorID: currentUser.userID,
        commentText: event.commentText,
      );
      emit(CommentAddedSuccessfully());
    });
    on<TextUpdateEvent>(
        (event, emit) => emit(TextUpdateState(isTextEmpty: event.isTextEmpty)));
  }

  @override
  Future<void> close() async {
    await commentsStreamSub?.cancel();
    await commentsRepository.cleanCommentsStreams();
    super.close();
  }

  updateLiveComments(List<SocialCommentModel> listOfLiveComments) {
    actualComments = listOfLiveComments;
    emit(UpdateLiveCommentsState(liveComments: listOfLiveComments));
  }
}
