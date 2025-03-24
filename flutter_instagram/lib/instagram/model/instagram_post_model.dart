import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instaflutter/core/model/media_container.dart';
import 'package:instaflutter/core/model/post_model.dart';
import 'package:instaflutter/instagram/model/instagram_user.dart';

class InstagramPostModel extends PostModel {
  List<String> loveReactionsIDs;

  bool isLoved = false;

  InstagramPostModel(
      {author,
      authorID = '',
      commentCount = 0,
      createdAt,
      id = '',
      location = '',
      postMedia = const [],
      postText = '',
      reactionsCount = 0,
      this.loveReactionsIDs = const []})
      : super(
          author: author ?? InstagramUser(),
          location: location,
          authorID: authorID,
          commentCount: commentCount,
          id: id,
          postMedia: postMedia,
          postText: postText,
          reactionsCount: reactionsCount,
          createdAt: createdAt is int ? createdAt : Timestamp.now().seconds,
        );

  bool isPostLoved(String userID) => loveReactionsIDs.contains(userID);

  factory InstagramPostModel.fromJson(Map<String, dynamic> parsedJson) {
    List<dynamic> postMedia = parsedJson['postMedia'] ?? [];
    List<MediaContainer> posts = [];
    for (int i = 0; i < postMedia.length; i++) {
      posts.add(MediaContainer.fromJson(postMedia[i]));
    }
    return InstagramPostModel(
      author: parsedJson.containsKey('author')
          ? InstagramUser.fromJson(
              Map<String, dynamic>.from(parsedJson['author']))
          : InstagramUser(),
      createdAt: parsedJson['createdAt'] is Timestamp
          ? (parsedJson['createdAt'] as Timestamp).seconds
          : parsedJson['createdAt'],
      authorID: parsedJson['authorID'] ?? '',
      id: parsedJson['id'] ?? '',
      commentCount: parsedJson['commentCount'] ?? 0,
      location: parsedJson['location'] ?? '',
      postText: parsedJson['postText'] ?? '',
      reactionsCount: parsedJson['reactionsCount'] ?? 0,
      postMedia: posts,
      loveReactionsIDs: List<String>.from(
          Map<String, dynamic>.from(parsedJson['reactions'])['love'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    List<Map<String, dynamic>> postMediaList = [];
    for (var post in postMedia) {
      postMediaList.add(post.toJson());
    }

    return {
      'author': author.toJson(),
      'createdAt': createdAt,
      'authorID': authorID,
      'id': id,
      'commentCount': commentCount,
      'location': location,
      'postText': postText,
      'reactionsCount': reactionsCount,
      'postMedia': postMediaList,
      'loveReactionsIDs': loveReactionsIDs,
    };
  }
}
