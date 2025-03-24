part of 'post_story_bloc.dart';

abstract class PostStoryState {}

class PostStoryInitial extends PostStoryState {}

class StoryPublishedState extends PostStoryState {}

class ControllerInitializedState extends PostStoryState {}

class ControllerPlayToggleState extends PostStoryState {}
