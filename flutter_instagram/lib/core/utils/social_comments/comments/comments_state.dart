part of 'comments_bloc.dart';

abstract class CommentsState {}

class CommentsInitial extends CommentsState {}

class CommentAddedSuccessfully extends CommentsState {}

class NewCommentsPageState extends CommentsState {
  List<SocialCommentModel> newPage;
  int oldPageKey;

  NewCommentsPageState({required this.newPage, required this.oldPageKey});
}

class UpdateLiveCommentsState extends CommentsState {
  List<SocialCommentModel> liveComments;

  UpdateLiveCommentsState({required this.liveComments});
}

class CommentsPageErrorState extends CommentsState {
  dynamic error;

  CommentsPageErrorState({required this.error});
}

class TextUpdateState extends CommentsState {
  bool isTextEmpty;

  TextUpdateState({required this.isTextEmpty});
}
