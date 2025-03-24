import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:instaflutter/core/ui/loading/loading_cubit.dart';
import 'package:instaflutter/core/utils/helper.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';
import 'package:instaflutter/instagram/ui/instagram_module/api/feed_api_manager.dart';
import 'package:photo_view/photo_view.dart';
import 'package:video_player/video_player.dart';

import 'post_story_bloc.dart';

class PostStoryWrapperWidget extends StatelessWidget {
  final InstagramUser currentUser;
  final File storyFile;
  final String storyType;

  const PostStoryWrapperWidget({
    super.key,
    required this.currentUser,
    required this.storyFile,
    required this.storyType,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PostStoryBloc(
        feedRepository: feedApiManager,
        currentUser: currentUser,
      ),
      child: PostStoryScreen(storyFile: storyFile, storyType: storyType),
    );
  }
}

class PostStoryScreen extends StatefulWidget {
  final File storyFile;
  final String storyType;

  const PostStoryScreen({
    super.key,
    required this.storyFile,
    required this.storyType,
  });

  @override
  State<PostStoryScreen> createState() => _PostStoryScreenState();
}

class _PostStoryScreenState extends State<PostStoryScreen> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.storyType == 'video') {
      _controller = VideoPlayerController.file(widget.storyFile)
        ..initialize().then((_) {
          if (!mounted) return;
          context.read<PostStoryBloc>().add(ControllerInitializedEvent());
        });
      _controller!.setLooping(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PostStoryBloc, PostStoryState>(
      listener: (context, state) {
        if (state is StoryPublishedState) {
          context.read<LoadingCubit>().hideLoading();
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(CupertinoIcons.clear, color: Colors.grey.shade300),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        floatingActionButton: widget.storyType == 'video'
            ? BlocBuilder<PostStoryBloc, PostStoryState>(
                buildWhen: (old, current) =>
                    current != old && current is ControllerPlayToggleState,
                builder: (context, state) {
                  return FloatingActionButton(
                    heroTag: 'videoStory',
                    onPressed: () {
                      _controller!.value.isPlaying
                          ? _controller?.pause()
                          : _controller?.play();
                      context.read<PostStoryBloc>().add(
                        ControllerPlayToggleEvent(),
                      );
                    },
                    child: Icon(
                      _controller!.value.isPlaying
                          ? CupertinoIcons.pause
                          : CupertinoIcons.play_arrow_solid,
                    ),
                  );
                },
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        body: Stack(
          children: [
            widget.storyType == 'image'
                ? PhotoView(imageProvider: Image.file(widget.storyFile).image)
                : BlocBuilder<PostStoryBloc, PostStoryState>(
                    buildWhen: (old, current) =>
                        current != old && current is ControllerInitializedState,
                    builder: (context, state) {
                      return Container(
                        color: Colors.black,
                        child: Center(
                          child: _controller!.value.isInitialized
                              ? AspectRatio(
                                  aspectRatio: _controller!.value.aspectRatio,
                                  child: VideoPlayer(_controller!),
                                )
                              : const SizedBox(),
                        ),
                      );
                    },
                  ),
            Positioned.directional(
              textDirection: Directionality.of(context),
              bottom: 16,
              end: 16,
              child: TextButton(
                style: TextButton.styleFrom(
                  shape: const StadiumBorder(),
                  backgroundColor: isDarkMode(context)
                      ? Colors.grey.shade700
                      : Colors.grey.shade300,
                ),
                onPressed: () => _postStory(widget.storyFile, widget.storyType),
                child: Text(
                  'Post',
                  style: TextStyle(
                    fontSize: 16,
                    color: isDarkMode(context)
                        ? Colors.grey.shade300
                        : Colors.grey.shade700,
                  ),
                ).tr(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  _postStory(File storyFile, String storyType) {
    context.read<LoadingCubit>().showLoading(
      context,
      'Uploading Your Story...'.tr(),
      false,
      const Color(colorPrimary),
    );
    context.read<PostStoryBloc>().add(
      PostNewStoryEvent(storyFile: storyFile, storyType: storyType),
    );
  }
}
