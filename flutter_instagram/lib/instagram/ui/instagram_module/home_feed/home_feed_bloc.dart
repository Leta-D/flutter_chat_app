// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/core/utils/user_report/api/user_report_repository.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/core/model/story_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/core/model/user.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_repository.dart';
part 'home_feed_event.dart';

part 'home_feed_state.dart';

class HomeFeedBloc extends Bloc<HomeFeedEvent, HomeFeedState> {
  final InstagramUser currentUser;
  final FeedRepository feedRepository;
  StreamSubscription? storiesStreamSub, postsStreamSub;
  final UserReportRepository userReportRepository;
  final bool fromDetailedPostView;

  HomeFeedBloc({
    required this.currentUser,
    required this.feedRepository,
    required this.userReportRepository,
    this.fromDetailedPostView = false,
  }) : super(HomeFeedInitial()) {
    on<FetchStoriesPageEvent>((event, emit) async {
      try {
        if (event.page == -1) {
          storiesStreamSub = feedRepository
              .listenToStories(currentUserID: currentUser.userID)
              .listen((listOfLiveStories) {
            updateLiveStories(listOfLiveStories);
          });
        } else {
          List<StoryModel> newStoriesPage = await feedRepository.fetchStories(
              currentUserID: currentUser.userID,
              page: event.page,
              size: event.size);
          emit(NewStoriesPageState(
              newPage: groupBy(
                newStoriesPage,
                (StoryModel story) => story.author.userID,
              ),
              oldPageKey: event.page));
        }
      } catch (e, s) {
        debugPrint('HomeFeedBloc.HomeFeedBloc $e $s');
        emit(StoriesPageErrorState(error: e));
      }
    });

    on<FetchPostsPageEvent>((event, emit) async {
      try {
        if (event.page == -1) {
          postsStreamSub = feedRepository
              .listenToPosts(userID: currentUser.userID)
              .listen((listOfLivePosts) {
            updateLivePosts(listOfLivePosts);
          });
        } else {
          List<InstagramPostModel> newPostsPage =
              await feedRepository.fetchPosts(
                  userID: currentUser.userID,
                  page: event.page,
                  size: event.size);
          emit(
              NewPostsPageState(newPage: newPostsPage, oldPageKey: event.page));
        }
      } catch (e, s) {
        debugPrint('HomeFeedBloc.HomeFeedBloc $e $s');
        emit(PostsPageErrorState(error: e));
      }
    });
    on<DeletePostEvent>((event, emit) async {
      await feedRepository.deletePost(
          postID: event.postID, authorID: currentUser.userID);
      emit(PostDeletedState(postID: event.postID));
    });
    on<AddPostReactionEvent>(
        (event, emit) async => await feedRepository.addReaction(
              postID: event.postID,
              reaction: event.reaction,
              authorID: currentUser.userID,
            ));

    on<BlockUserEvent>((event, emit) async {
      bool isSuccessful = await userReportRepository.markAbuse(
          destUserID: event.targetUser.userID,
          abuseType: event.action,
          sourceUserID: currentUser.userID);
      if (isSuccessful) {
        emit(UserReportDoneState(
          event.action == reportUserAction
              ? '{} has been blocked.'.tr(args: [event.targetUser.fullName()])
              : '{}\'s post has been reported and publisher blocked.'
                  .tr(args: [event.targetUser.fullName()]),
          event.targetUser.userID,
        ));
      } else {
        emit(BlockUserErrorState(
          errorMessage: event.action == reportUserAction
              ? 'Couldn\'t block {}, please try again later.'.tr(args: [
                  event.targetUser.fullName(),
                ])
              : 'Couldn\'t report {}\'s post, please try again later.'
                  .tr(args: [
                  event.targetUser.fullName(),
                ]),
        ));
      }
    });
  }

  @override
  Future<void> close() async {
    if (!fromDetailedPostView) {
      feedRepository.cleanFeedStreams();
      storiesStreamSub?.cancel();
      postsStreamSub?.cancel();
    }
    super.close();
  }

  updateLiveStories(List<StoryModel> listOfLiveStories) {
    var storiesMap = <String, List<StoryModel>>{};
    storiesMap[currentUser.userID] = [];
    storiesMap.addAll(groupBy(
        listOfLiveStories..sort((a, b) => a.createdAt.compareTo(b.createdAt)),
        (StoryModel story) => story.author.userID));
    emit(UpdateLiveStoriesState(liveStories: storiesMap));
  }

  updateLivePosts(List<InstagramPostModel> listOfLivePosts) =>
      emit(UpdateLivePostsState(livePosts: listOfLivePosts));
}
