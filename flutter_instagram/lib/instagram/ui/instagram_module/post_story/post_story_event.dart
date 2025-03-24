part of 'post_story_bloc.dart';

abstract class PostStoryEvent {}

class PostNewStoryEvent extends PostStoryEvent {
  File storyFile;
  String storyType;

  PostNewStoryEvent({required this.storyFile, required this.storyType});
}

class ControllerInitializedEvent extends PostStoryEvent {}

class ControllerPlayToggleEvent extends PostStoryEvent {}
