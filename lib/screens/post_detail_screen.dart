import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import '../../models/post_model.dart';

class PostDetailScreen extends StatefulWidget {
  final PostModel? post; // ✅ เปลี่ยนเป็น optional
  final String? postId;  // ✅ เพิ่ม postId สำหรับกรณีมาจาก Notification
  final bool isGroup;

  const PostDetailScreen({
    super.key,
    this.post,
    this.postId,
    this.isGroup = false,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    // ✅ โหลดวิดีโอเฉพาะเมื่อ post มีค่า
    if (widget.post?.videoUrl != null && widget.post!.videoUrl!.isNotEmpty) {
      _videoController = VideoPlayerController.network(widget.post!.videoUrl!)
        ..initialize().then((_) {
          setState(() => _isVideoInitialized = true);
        });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ รองรับการเปิดผ่าน arguments จาก Navigator.pushNamed
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final postId = widget.postId ?? args?['postId'] ?? widget.post?.id;

    if (postId == null) {
      return const Scaffold(
        body: Center(child: Text('❌ ไม่พบข้อมูลโพสต์')),
      );
    }

    final collectionName = widget.isGroup ? 'group_posts' : 'posts';
    final postRef = FirebaseFirestore.instance.collection(collectionName).doc(postId);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: Text(
          widget.isGroup ? 'โพสต์ในกลุ่ม' : 'รายละเอียดโพสต์',
          style: const TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: postRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF9B72CF)),
            );
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text('❌ ไม่พบโพสต์นี้'),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final post = PostModel.fromMap(data);

          // ✅ โหลดวิดีโอจาก post ในฐานข้อมูล (กรณีเปิดจากแจ้งเตือน)
          if (_videoController == null &&
              post.videoUrl != null &&
              post.videoUrl!.isNotEmpty) {
            _videoController = VideoPlayerController.network(post.videoUrl!)
              ..initialize().then((_) {
                setState(() => _isVideoInitialized = true);
              });
          }

          final comments = List<Map<String, dynamic>>.from(data['comments'] ?? []);
          comments.sort((a, b) {
            final aTime = (a['createdAt'] is Timestamp)
                ? (a['createdAt'] as Timestamp).toDate()
                : DateTime.tryParse(a['createdAt'] ?? '') ?? DateTime.now();
            final bTime = (b['createdAt'] is Timestamp)
                ? (b['createdAt'] as Timestamp).toDate()
                : DateTime.tryParse(b['createdAt'] ?? '') ?? DateTime.now();
            return bTime.compareTo(aTime);
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ เนื้อหาโพสต์
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.content,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Color(0xFF4A306D),
                        ),
                      ),
                      const SizedBox(height: 10),

                      if (post.imageUrl != null && post.imageUrl!.isNotEmpty)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            post.imageUrl!,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                        ),

                      if (post.videoUrl != null && post.videoUrl!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: AspectRatio(
                            aspectRatio: _isVideoInitialized
                                ? _videoController!.value.aspectRatio
                                : 16 / 9,
                            child: _isVideoInitialized
                                ? Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: VideoPlayer(_videoController!),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            if (_videoController!.value.isPlaying) {
                                              _videoController!.pause();
                                            } else {
                                              _videoController!.play();
                                            }
                                          });
                                        },
                                        child: Icon(
                                          _videoController!.value.isPlaying
                                              ? Icons.pause_circle_filled
                                              : Icons.play_circle_fill,
                                          size: 56,
                                          color: const Color(0xFF9B72CF),
                                        ),
                                      ),
                                    ],
                                  )
                                : const Center(
                                    child: CircularProgressIndicator(
                                      color: Color(0xFF9B72CF),
                                    ),
                                  ),
                          ),
                        ),

                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('👍 ${post.likes.length} ถูกใจ',
                              style: const TextStyle(color: Colors.grey)),
                          Text('💬 ${comments.length} ความคิดเห็น',
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                const Divider(color: Color(0xFFD6C9F0)),

                const Text(
                  'ความคิดเห็น',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A306D),
                  ),
                ),
                const SizedBox(height: 8),

                if (comments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Center(
                      child: Text(
                        'ยังไม่มีความคิดเห็น 💬',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  )
                else
                  ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      final userId = comment['userId'] ?? 'Unknown';
                      final text = comment['text'] ?? '';

                      return FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('users')
                            .doc(userId)
                            .get(),
                        builder: (context, userSnapshot) {
                          String displayName = 'ไม่ทราบชื่อ';
                          String? photoUrl;

                          if (userSnapshot.hasData && userSnapshot.data!.exists) {
                            final userData =
                                userSnapshot.data!.data() as Map<String, dynamic>;
                            displayName = userData['username'] ?? 'ไม่ทราบชื่อ';
                            photoUrl = userData['photoUrl'];
                          }

                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundImage:
                                    (photoUrl != null && photoUrl.isNotEmpty)
                                        ? NetworkImage(photoUrl)
                                        : null,
                                backgroundColor: const Color(0xFFD9CFF3),
                                child: (photoUrl == null || photoUrl.isEmpty)
                                    ? const Icon(Icons.person,
                                        color: Color(0xFF9B72CF))
                                    : null,
                              ),
                              title: Text(
                                text,
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 15,
                                ),
                              ),
                              subtitle: Text(
                                'โดย $displayName',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.grey),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
