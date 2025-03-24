import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_repository.dart';

part 'post_story_event.dart';

part 'post_story_state.dart';

class PostStoryBloc extends Bloc<PostStoryEvent, PostStoryState> {
  final FeedRepository feedRepository;
  final InstagramUser currentUser;

  PostStoryBloc({
    required this.feedRepository,
    required this.currentUser,
  }) : super(PostStoryInitial()) {
    on<PostNewStoryEvent>((event, emit) async {
      await feedRepository.publishStory(
          storyFile: event.storyFile,
          storyType: event.storyType,
          authorID: currentUser.userID);

      emit(StoryPublishedState());
    });

    on<ControllerInitializedEvent>(
        (event, emit) => emit(ControllerInitializedState()));

    on<ControllerPlayToggleEvent>(
        (event, emit) => emit(ControllerPlayToggleState()));
  }
}
