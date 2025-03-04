import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instaflutter/core/model/user.dart';

class SocialCommentModel {
  String authorID;

  String id;

  String commentText;

  int createdAt;

  String postID;

  User author;

  SocialCommentModel({
    this.authorID = '',
    this.id = '',
    this.commentText = '',
    createdAt,
    this.postID = '',
    author,
  })  : author = author ?? User(),
        createdAt = createdAt is int ? createdAt : Timestamp.now().seconds;

  factory SocialCommentModel.fromJson(Map<String, dynamic> parsedJson) {
    return SocialCommentModel(
      authorID: parsedJson['authorID'] ?? '',
      id: parsedJson['id'] ?? '',
      commentText: parsedJson['commentText'] ?? '',
      createdAt: parsedJson['createdAt'] is Timestamp
          ? (parsedJson['createdAt'] as Timestamp).seconds
          : parsedJson['createdAt'],
      postID: parsedJson['postID'] ?? '',
      author: parsedJson.containsKey('author')
          ? User.fromJson(Map<String, dynamic>.from(parsedJson['author']))
          : User(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'authorID': authorID,
      'commentText': commentText,
      'createdAt': createdAt,
      'id': id,
      'postID': postID,
      'author': author.toJson(),
    };
  }
}
