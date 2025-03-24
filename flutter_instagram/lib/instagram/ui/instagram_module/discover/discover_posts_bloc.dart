import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:instaflutter/instagram/model/instagram_post_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_repository.dart';

part 'discover_posts_event.dart';

part 'discover_posts_state.dart';

class DiscoverPostsBloc extends Bloc<DiscoverPostsEvent, DiscoverPostsState> {
  final InstagramUser currentUser;
  final FeedRepository feedRepository;

  DiscoverPostsBloc({
    required this.currentUser,
    required this.feedRepository,
  }) : super(DiscoverPostsInitial()) {
    on<FetchDiscoverFeedPosts>((event, emit) async {
      try {
        List<InstagramPostModel> posts =
            await feedRepository.fetchDiscoverFeedPosts(
          currentUserID: currentUser.userID,
          page: event.page,
          size: event.size,
        );
        emit(NewFeedState(posts: posts, oldPageKey: event.page));
      } catch (e, s) {
        debugPrint('DiscoverPostsBloc.DiscoverPostsBloc $e $s');
        emit(PageErrorState(error: e));
      }
    });
  }
}
