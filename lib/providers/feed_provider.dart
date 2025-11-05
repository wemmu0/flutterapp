import 'package:flutter/material.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

class FeedProvider with ChangeNotifier {
  final PostService _postService = PostService();

  List<PostModel> _feedPosts = [];
  List<PostModel> get feedPosts => _feedPosts;

  void startFeed() {
    _postService.streamPosts().listen((posts) {
      _feedPosts = posts;
      notifyListeners();
    });
  }
}
