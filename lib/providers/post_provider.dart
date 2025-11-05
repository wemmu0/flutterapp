import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/legacy.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// ✅ Provider หลักสำหรับจัดการโพสต์
final postProvider = StateNotifierProvider<PostNotifier, List<PostModel>>(
  (ref) => PostNotifier(),
);

class PostNotifier extends StateNotifier<List<PostModel>> {
  final PostService _postService = PostService();
  StreamSubscription<List<PostModel>>? _subscription;

  PostNotifier() : super([]) {
    fetchPosts();
  }

  /// 📥 ดึงโพสต์ทั้งหมดแบบ Stream
  Future<void> fetchPosts() async {
    await _subscription?.cancel();
    _subscription = _postService.streamPosts().listen((posts) {
      state = posts;
    });
  }

  /// 🔄 โหลดโพสต์ทั้งหมดแบบครั้งเดียว
  Future<void> reloadPosts() async {
    final posts = await _postService.getPostsOnce();
    state = posts;
  }

  /// 📝 สร้างโพสต์ใหม่ (รองรับ hashtag)
  Future<void> createPost(
    String userId,
    String content,
    File? imageFile, {
    File? videoFile,
    List<String>? hashtags,
  }) async {
    await _postService.createPost(
      userId: userId,
      content: content,
      imageFile: imageFile,
      videoFile: videoFile,
      hashtags: hashtags,
    );

    // ✅ อัปเดตข้อมูล hashtags
    if (hashtags != null && hashtags.isNotEmpty) {
      for (var tag in hashtags) {
        await FirebaseFirestore.instance
            .collection('hashtags')
            .doc(tag)
            .set({
          'name': tag,
          'count': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
  }

  /// 🧑‍🤝‍🧑 สร้างโพสต์ในกลุ่ม (รองรับ hashtag)
  Future<void> createGroupPost(
    String userId,
    String groupId,
    String content,
    File? imageFile, {
    File? videoFile,
    List<String>? hashtags,
  }) async {
    await _postService.createGroupPost(
      userId: userId,
      groupId: groupId,
      content: content,
      imageFile: imageFile,
      videoFile: videoFile,
      hashtags: hashtags,
    );

    if (hashtags != null && hashtags.isNotEmpty) {
      for (var tag in hashtags) {
        await FirebaseFirestore.instance
            .collection('hashtags')
            .doc(tag)
            .set({
          'name': tag,
          'count': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }
  }

  /// 🗑️ ลบโพสต์
  Future<void> deletePost(String postId, {bool isGroup = false}) async {
    await _postService.deletePost(postId, isGroup: isGroup);
  }

  /// ✏️ แก้ไขโพสต์ (ข้อความ + ไฟล์รูป/วิดีโอใหม่)
  Future<void> editPost(
    PostModel post,
    String newContent, {
    File? newFile, // ✅ รองรับได้ทั้งภาพและวิดีโอ
    bool isGroup = false,
  }) async {
    try {
      String? mediaUrl = post.imageUrl;
      String mediaType = post.mediaType ?? 'image';

      if (newFile != null) {
        final ext = newFile.path.split('.').last.toLowerCase();
        final isVideo = ['mp4', 'mov', 'avi', 'mkv'].contains(ext);
        mediaType = isVideo ? 'video' : 'image';

        final ref = FirebaseStorage.instance
            .ref()
            .child('posts/${post.id}_${DateTime.now().millisecondsSinceEpoch}.$ext');
        await ref.putFile(newFile);
        mediaUrl = await ref.getDownloadURL();
      }

      final collection = FirebaseFirestore.instance
          .collection(isGroup ? 'group_posts' : 'posts');

      await collection.doc(post.id).update({
        'content': newContent,
        'imageUrl': mediaUrl,
        'mediaType': mediaType,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// ✏️📸 แก้ไขโพสต์แบบกำหนด content/image/video แยกได้
  Future<void> updatePost(
    String postId, {
    String? newContent,
    File? newImage,
    File? newVideo,
    bool isGroup = false,
  }) async {
    try {
      String? imageUrl;
      String? videoUrl;

      // 🖼️ อัปโหลดรูปใหม่
      if (newImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('posts/$postId/image_${DateTime.now().millisecondsSinceEpoch}.jpg');
        await ref.putFile(newImage);
        imageUrl = await ref.getDownloadURL();
      }

      // 🎥 อัปโหลดวิดีโอใหม่
      if (newVideo != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('posts/$postId/video_${DateTime.now().millisecondsSinceEpoch}.mp4');
        await ref.putFile(newVideo);
        videoUrl = await ref.getDownloadURL();
      }

      final collection =
          FirebaseFirestore.instance.collection(isGroup ? 'group_posts' : 'posts');

      await collection.doc(postId).update({
        if (newContent != null) 'content': newContent,
        if (imageUrl != null) 'imageUrl': imageUrl,
        if (videoUrl != null) 'videoUrl': videoUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// 👍 กดถูกใจ
  Future<void> likePost(String postId, String uid, {bool isGroup = false}) async {
    await _postService.likePost(postId, uid, isGroup: isGroup);
  }

  /// 👎 ไม่ถูกใจ
  Future<void> dislikePost(String postId, String uid, {bool isGroup = false}) async {
    await _postService.dislikePost(postId, uid, isGroup: isGroup);
  }

  /// ❤️😂😮😢😡 ปฏิกิริยา (Reaction)
  Future<void> addReaction(
    String postId,
    String uid,
    String emoji, {
    bool isGroup = false,
  }) async {
    await _postService.addReaction(postId, uid, emoji, isGroup: isGroup);
  }

  /// 💬 เพิ่มคอมเมนต์
  Future<void> addComment(
    String postId,
    Map<String, dynamic> comment, {
    bool isGroup = false,
  }) async {
    await _postService.addComment(postId, commentMap: comment, isGroup: isGroup);
  }

  /// 🚩 รายงานโพสต์
  Future<void> reportPost(String postId, String reporterId) async {
    try {
      await FirebaseFirestore.instance.collection('reports').add({
        'postId': postId,
        'reporterId': reporterId,
        'timestamp': Timestamp.now(),
      });
    } catch (e) {
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
