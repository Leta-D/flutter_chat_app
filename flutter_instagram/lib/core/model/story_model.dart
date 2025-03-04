import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instaflutter/core/model/user.dart';

class StoryModel {
  User author;

  int createdAt;

  String authorID;

  String id;

  String storyMediaURL;

  String storyType;

  StoryModel(
      {author,
      createdAt,
      this.authorID = '',
      this.id = '',
      this.storyMediaURL = '',
      this.storyType = ''})
      : author = author ?? User(),
        createdAt = createdAt is int ? createdAt : Timestamp.now().seconds;

  factory StoryModel.fromJson(Map<String, dynamic> parsedJson) {
    return StoryModel(
        author: User.fromJson(Map<String, dynamic>.from(parsedJson['author'])),
        createdAt: parsedJson['createdAt'] is Timestamp
            ? (parsedJson['createdAt'] as Timestamp).seconds
            : parsedJson['createdAt'],
        authorID: parsedJson['authorID'] ?? '',
        id: parsedJson['id'] ?? '',
        storyMediaURL: parsedJson['storyMediaURL'] ?? '',
        storyType: parsedJson['storyType'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {
      'author': author.toJson(),
      'createdAt': createdAt,
      'authorID': authorID,
      'id': id,
      'storyMediaURL': storyMediaURL,
      'storyType': storyType
    };
  }
}
