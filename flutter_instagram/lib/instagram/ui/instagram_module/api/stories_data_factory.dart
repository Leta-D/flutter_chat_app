import 'package:instaflutter/core/model/story_model.dart';
import 'package:instaflutter/constants.dart';

class StoriesDataFactory {
  Map<String, List<StoryModel>> liveStories = {};
  Map<String, List<StoryModel>> historicalStories = {};

  StoriesDataFactory({this.liveStories = const {}, historicalStories})
      : historicalStories = historicalStories ?? {};

  set newLiveStories(Map<String, List<StoryModel>> value) {
    if (value.length == liveCollectionLimit) {
      historicalStories.addAll(liveStories);
      historicalStories.removeWhere((historicalKey, historicalValue) =>
          value.keys.where((liveKey) => liveKey == historicalKey).isNotEmpty);
    }
    liveStories = value;
  }

  appendHistoricalStories(Map<String, List<StoryModel>> value) {
    historicalStories.removeWhere((historicalKey, historicalValue) =>
        value.keys.where((liveKey) => liveKey == historicalKey).isNotEmpty);
    historicalStories.addAll(value);
  }

  Map<String, List<StoryModel>> getAllStories() =>
      {...liveStories, ...historicalStories};
}
