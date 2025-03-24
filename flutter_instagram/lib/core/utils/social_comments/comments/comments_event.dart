part of 'comments_bloc.dart';

abstract class CommentsEvent {}

class AddNewComment extends CommentsEvent {
  String commentText;

  AddNewComment({required this.commentText});
}

class FetchCommentsPageEvent extends CommentsEvent {
  int page;
  int size;

  FetchCommentsPageEvent({required this.page, required this.size});
}

class TextUpdateEvent extends CommentsEvent {
  bool isTextEmpty;

  TextUpdateEvent({required this.isTextEmpty});
}
