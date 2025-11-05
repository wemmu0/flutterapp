import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';
import 'storage_service.dart';
import 'notification_service.dart'; 

class PostService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final StorageService _storageService = StorageService();

  /// 🔹 สร้าง ID โพสต์ใหม่
  Future<String> _createPostId({bool isGroup = false}) async {
    final col = isGroup ? 'group_posts' : 'posts';
    return _firestore.collection(col).doc().id;
  }

  /// 📝 สร้างโพสต์ใหม่ (พร้อมรองรับภาพ / วิดีโอ / hashtag)
  Future<void> createPost({
    required String userId,
    required String content,
    File? imageFile,
    File? videoFile,
    String? groupId,
    bool isGroup = false,
    List<String>? hashtags,
  }) async {
    final col = isGroup ? 'group_posts' : 'posts';
    final postId = await _createPostId(isGroup: isGroup);

    String? uploadedImageUrl;
    String? uploadedVideoUrl;

    // 🖼️ Upload รูป
    if (imageFile != null) {
      uploadedImageUrl = await _storageService.uploadFile(
        file: imageFile,
        path: '$col/$postId.jpg',
      );
    }

    // 🎥 Upload วิดีโอ
    if (videoFile != null) {
      uploadedVideoUrl = await _storageService.uploadFile(
        file: videoFile,
        path: '$col/$postId.mp4',
      );
    }

    // 👤 ข้อมูลผู้ใช้
    final userSnap = await _firestore.collection('users').doc(userId).get();
    final userData = userSnap.data();
    final username = userData?['username'] ?? 'Unknown';
    final userPhotoUrl = userData?['photoUrl'] ?? '';

    final postData = {
      'id': postId,
      'userId': userId,
      'username': username,
      'userPhotoUrl': userPhotoUrl,
      'content': content,
      'imageUrl': uploadedImageUrl,
      'videoUrl': uploadedVideoUrl,
      'localCreatedAt': DateTime.now().toIso8601String(),
      'serverCreatedAt': FieldValue.serverTimestamp(),
      'likes': [],
      'dislikes': [],
      'reactions': [],
      'comments': [],
      'hashtags': hashtags ?? [],
    };

    if (isGroup && groupId != null) postData['groupId'] = groupId;

    await _firestore.collection(col).doc(postId).set(postData);
  }

  /// 📡 ดึงโพสต์ทั้งหมดแบบ Stream
  Stream<List<PostModel>> streamPosts({bool isGroup = false, String? groupId}) {
    var query = _firestore
        .collection(isGroup ? 'group_posts' : 'posts')
        .orderBy('serverCreatedAt', descending: true);

    if (isGroup && groupId != null) {
      query = query.where('groupId', isEqualTo: groupId);
    }

    return query.snapshots().map((snap) {
      return snap.docs.map((doc) {
        return PostModel.fromMap(doc.data());
      }).toList();
    });
  }

  /// 🗑️ ลบโพสต์
  Future<void> deletePost(String postId, {bool isGroup = false}) async {
    final col = isGroup ? 'group_posts' : 'posts';
    await _firestore.collection(col).doc(postId).delete();
  }

  /// ✍️ แก้ไขโพสต์ (ข้อความ / ภาพ / วิดีโอ)
  Future<void> updatePostContent({
    required String postId,
    String? newContent,
    File? newImage,
    File? newVideo,
    bool isGroup = false,
  }) async {
    final col = isGroup ? 'group_posts' : 'posts';
    final postRef = _firestore.collection(col).doc(postId);
    final updateData = <String, dynamic>{};

    if (newContent != null && newContent.isNotEmpty) {
      updateData['content'] = newContent;
    }

    // 🖼️ Upload รูปใหม่
    if (newImage != null) {
      final imageUrl = await _storageService.uploadFile(
        file: newImage,
        path: '$col/$postId.jpg',
      );
      updateData['imageUrl'] = imageUrl;
    }

    // 🎥 Upload วิดีโอใหม่
    if (newVideo != null) {
      final videoUrl = await _storageService.uploadFile(
        file: newVideo,
        path: '$col/$postId.mp4',
      );
      updateData['videoUrl'] = videoUrl;
    }

    if (updateData.isNotEmpty) await postRef.update(updateData);
  }

  /// ❤️ กดถูกใจโพสต์ (Like)
  Future<void> likePost(String postId, String userId, {bool isGroup = false}) async {
    final col = isGroup ? 'group_posts' : 'posts';
    final ref = _firestore.collection(col).doc(postId);

    await ref.update({
      'likes': FieldValue.arrayUnion([userId]),
      'dislikes': FieldValue.arrayRemove([userId]),
    });

    final postSnap = await ref.get();
    if (!postSnap.exists) return;
    final data = postSnap.data()!;
    final postOwnerId = data['userId'];

    if (postOwnerId != userId) {
      final userSnap = await _firestore.collection('users').doc(userId).get();
      final username = userSnap.data()?['username'] ?? 'ไม่ทราบชื่อ';
      final photoUrl = userSnap.data()?['photoUrl'] ?? '';

      await NotificationService().sendLikeNotification(
        postOwnerId: postOwnerId,
        senderId: userId,
        senderName: username,
        senderPhoto: photoUrl,
        postId: postId,
      );
    }
  }

  /// 👎 ไม่ถูกใจโพสต์ (Dislike)
  Future<void> dislikePost(String postId, String userId, {bool isGroup = false}) async {
    final col = isGroup ? 'group_posts' : 'posts';
    final ref = _firestore.collection(col).doc(postId);
    await ref.update({
      'dislikes': FieldValue.arrayUnion([userId]),
      'likes': FieldValue.arrayRemove([userId]),
    });
  }

  /// 😍 แสดงอารมณ์ (Reaction)
  Future<void> addReaction(String postId, String userId, String emoji,
      {bool isGroup = false}) async {
    final col = isGroup ? 'group_posts' : 'posts';
    final postRef = _firestore.collection(col).doc(postId);
    final snap = await postRef.get();
    if (!snap.exists) return;

    final data = snap.data()!;
    final reactions = List<Map<String, dynamic>>.from(data['reactions'] ?? []);
    reactions.removeWhere((r) => r['userId'] == userId);
    reactions.add({'userId': userId, 'emoji': emoji});

    await postRef.update({'reactions': reactions});

    // ✅ แจ้งเตือนเจ้าของโพสต์
    final postOwnerId = data['userId'];
    if (postOwnerId != userId) {
      final userSnap = await _firestore.collection('users').doc(userId).get();
      final username = userSnap.data()?['username'] ?? 'ไม่ทราบชื่อ';
      final photoUrl = userSnap.data()?['photoUrl'] ?? '';

      await NotificationService().sendReactionNotification(
        postOwnerId: postOwnerId,
        senderId: userId,
        senderName: username,
        senderPhoto: photoUrl,
        postId: postId,
        emoji: emoji,
      );
    }
  }

  /// 💬 เพิ่มคอมเมนต์ในโพสต์
  Future<void> addComment(
    String postId, {
    String? userId,
    String? text,
    Map<String, dynamic>? commentMap,
    bool isGroup = false,
  }) async {
    final col = isGroup ? 'group_posts' : 'posts';
    final postRef = _firestore.collection(col).doc(postId);
    final snap = await postRef.get();
    if (!snap.exists) return;

    Map<String, dynamic> commentData;

    if (commentMap != null) {
      commentData = commentMap;
    } else if (userId != null && text != null) {
      final userSnap = await _firestore.collection('users').doc(userId).get();
      final userData = userSnap.data();
      final username = userData?['username'] ?? 'Unknown';
      final photoUrl = userData?['photoUrl'] ?? '';

      commentData = {
        'userId': userId,
        'username': username,
        'userPhotoUrl': photoUrl,
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      };
    } else {
      throw Exception('Invalid comment input');
    }

    await postRef.update({
      'comments': FieldValue.arrayUnion([commentData]),
    });

    // ✅ แจ้งเตือนเจ้าของโพสต์
    final postOwnerId = (snap.data() as Map<String, dynamic>)['userId'];
    if (postOwnerId != commentData['userId']) {
      await NotificationService().sendCommentNotification(
        postOwnerId: postOwnerId,
        senderId: commentData['userId'],
        senderName: commentData['username'],
        senderPhoto: commentData['userPhotoUrl'],
        postId: postId,
        commentText: commentData['text'],
      );
    }
  }

  /// 📥 โหลดโพสต์ทั้งหมดแบบครั้งเดียว
  Future<List<PostModel>> getPostsOnce({bool isGroup = false, String? groupId}) async {
    final col = isGroup ? 'group_posts' : 'posts';
    Query query = _firestore.collection(col).orderBy('serverCreatedAt', descending: true);

    if (isGroup && groupId != null) {
      query = query.where('groupId', isEqualTo: groupId);
    }

    final snapshot = await query.get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return PostModel.fromMap(data);
    }).toList();
  }

  /// 👥 สร้างโพสต์ในกลุ่ม
  Future<void> createGroupPost({
    required String userId,
    required String groupId,
    required String content,
    File? imageFile,
    File? videoFile,
    List<String>? hashtags,
  }) async {
    await createPost(
      userId: userId,
      groupId: groupId,
      content: content,
      imageFile: imageFile,
      videoFile: videoFile,
      hashtags: hashtags,
      isGroup: true,
    );
  }
}
