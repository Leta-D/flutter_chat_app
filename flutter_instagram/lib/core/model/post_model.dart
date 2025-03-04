import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instaflutter/core/model/media_container.dart';
import 'package:instaflutter/core/model/user.dart';

class PostModel {
  User author;

  String authorID;

  num commentCount;

  int createdAt;

  String id;

  String location;

  List<MediaContainer> postMedia;

  String postText;

  num reactionsCount;

  PostModel({
    author,
    this.authorID = '',
    this.commentCount = 0,
    createdAt,
    this.id = '',
    this.location = '',
    this.postMedia = const [],
    this.postText = '',
    this.reactionsCount = 0,
  })  : author = author ?? User(),
        createdAt = createdAt is int ? createdAt : Timestamp.now().seconds;
}
