import 'package:flutter/material.dart';
import 'package:instaflutter/instagram/instagram_app_config.dart';
import 'package:instaflutter/core/model/story_model.dart';
import 'package:story_view/story_view.dart';

class StoryPage extends StatefulWidget {
  final List<StoryModel> stories;

  const StoryPage({super.key, required this.stories});

  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> {
  List<StoryItem> stories = [];
  StoryController controller = StoryController();

  @override
  void initState() {
    super.initState();
    for (var story in widget.stories) {
      if (story.storyType.contains('image')) {
        stories.add(
          StoryItem.pageImage(url: story.storyMediaURL, controller: controller),
        );
      } else if (story.storyType.contains('video')) {
        stories.add(
          StoryItem.pageVideo(story.storyMediaURL, controller: controller),
        );
      } else {
        stories.add(
          StoryItem.text(
            title: story.storyMediaURL,
            backgroundColor: const Color(colorPrimary),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StoryView(
        controller: controller,
        storyItems: stories,
        onComplete: () {
          Navigator.of(context).pop();
        },
        onVerticalSwipeComplete: (v) {
          if (v == Direction.down) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
