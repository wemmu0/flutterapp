import 'package:my_app/screens/comment_screen.dart';
import 'package:my_app/screens/edit_post_screen.dart';
import 'package:my_app/screens/post_detail_screen.dart';
import '../screens/report_screen.dart'; 
import '../screens/hashtag_search_screen.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';
import '../providers/auth_provider.dart';

class PostWidget extends ConsumerStatefulWidget {
  final PostModel post;

  const PostWidget({super.key, required this.post});

  factory PostWidget.fromGroupDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final post = PostModel.fromMap(data, doc.id);
    return PostWidget(post: post);
  }

  factory PostWidget.fromPostDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final post = PostModel.fromMap(data, doc.id);
    return PostWidget(post: post);
  }

  @override
  ConsumerState<PostWidget> createState() => _PostWidgetState();
}

class _PostWidgetState extends ConsumerState<PostWidget> {
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();

    if (widget.post.mediaType == 'video' &&
        widget.post.mediaUrl != null &&
        widget.post.mediaUrl!.isNotEmpty) {
      _videoController = VideoPlayerController.network(widget.post.mediaUrl!)
        ..initialize().then((_) {
          if (mounted) setState(() => _isVideoInitialized = true);
        });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

    /// 🏷️ ทำให้ hashtag กดได้ (แม้จะติดกับข้อความ)
  Widget _buildHashtagText(String text) {
    final spans = <TextSpan>[];
    final regex = RegExp(r'(#[^\s#]+)'); // 🟣 จับทุกคำที่ขึ้นต้นด้วย #

    final matches = regex.allMatches(text);
    int currentIndex = 0;

    for (final match in matches) {
      // ✍️ เพิ่มข้อความก่อนหน้า hashtag (ถ้ามี)
      if (match.start > currentIndex) {
        spans.add(
          TextSpan(
            text: text.substring(currentIndex, match.start),
            style: const TextStyle(color: Colors.black),
          ),
        );
      }

      final hashtag = text.substring(match.start + 1, match.end); // ตัดเครื่องหมาย #
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end), // รวม # ไปด้วย
          style: const TextStyle(
            color: Colors.blue,
            fontWeight: FontWeight.bold,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => HashtagSearchScreen(hashtag: hashtag),
                ),
              );
            },
        ),
      );

      currentIndex = match.end;
    }

    // ✍️ เพิ่มข้อความส่วนท้าย (ถ้ามี)
    if (currentIndex < text.length) {
      spans.add(
        TextSpan(
          text: text.substring(currentIndex),
          style: const TextStyle(color: Colors.black),
        ),
      );
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(fontSize: 16),
        children: spans,
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final postProv = ref.read(postProvider.notifier);
    final currentUser = ref.watch(authProvider).user;
    final isOwner = currentUser?.uid == post.userId;

    final Map<String, int> reactionCounts = {};
    for (var r in post.reactions) {
      final emoji = r['emoji'] ?? '';
      if (emoji.isNotEmpty) {
        reactionCounts[emoji] = (reactionCounts[emoji] ?? 0) + 1;
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      elevation: 3,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => PostDetailScreen(post: post)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 👤 Header — รูปโปรไฟล์ + ชื่อ + เมนู ⋮
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(post.userId)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData || !snapshot.data!.exists) {
                            return const CircleAvatar(
                              radius: 18,
                              child: Icon(Icons.person, size: 18),
                            );
                          }
                          final userData =
                              snapshot.data!.data() as Map<String, dynamic>;
                          final photoUrl = userData['photoUrl'] ?? '';
                          final username = userData['username'] ?? 'Unknown';

                          return Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundImage: photoUrl.isNotEmpty
                                    ? NetworkImage(photoUrl)
                                    : null,
                                child: photoUrl.isEmpty
                                    ? const Icon(Icons.person, size: 18)
                                    : null,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                username,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditPostScreen(
                              post: post,
                              isGroup: post.isGroup,
                            ),
                          ),
                        );
                      } else if (value == 'delete') {
                        await postProv.deletePost(post.id,
                            isGroup: post.isGroup);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('🗑️ ลบโพสต์แล้ว')),
                        );
                      } else if (value == 'report') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReportScreen(
                              postId: post.id,
                              postOwnerId: post.userId,
                            ),
                          ),
                        );
                      }
                    },
                    itemBuilder: (context) {
                      if (isOwner) {
                        return const [
                          PopupMenuItem(
                              value: 'edit', child: Text('✏️ แก้ไขโพสต์')),
                          PopupMenuItem(
                              value: 'delete', child: Text('🗑️ ลบโพสต์')),
                        ];
                      } else {
                        return const [
                          PopupMenuItem(
                              value: 'report', child: Text('🚩 รายงานโพสต์')),
                        ];
                      }
                    },
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // 📝 เนื้อหาโพสต์ (รองรับ hashtag)
              if (post.content.isNotEmpty) _buildHashtagText(post.content),

              // 🖼️ รูปภาพ
              if (post.mediaType == 'image' &&
                  post.mediaUrl != null &&
                  post.mediaUrl!.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(post.mediaUrl!),
                  ),
                ),
              ],

              // 🎥 วิดีโอ
              if (post.mediaType == 'video' &&
                  post.mediaUrl != null &&
                  post.mediaUrl!.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: AspectRatio(
                    aspectRatio: _isVideoInitialized
                        ? _videoController!.value.aspectRatio
                        : 16 / 9,
                    child: _isVideoInitialized
                        ? Stack(
                            alignment: Alignment.center,
                            children: [
                              VideoPlayer(_videoController!),
                              IconButton(
                                icon: Icon(
                                  _videoController!.value.isPlaying
                                      ? Icons.pause_circle_filled
                                      : Icons.play_circle_fill,
                                  size: 48,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  setState(() {
                                    if (_videoController!.value.isPlaying) {
                                      _videoController!.pause();
                                    } else {
                                      _videoController!.play();
                                    }
                                  });
                                },
                              ),
                            ],
                          )
                        : const Center(child: CircularProgressIndicator()),
                  ),
                ),
              ],

              const SizedBox(height: 8),

              // ✅ reactions
              if (reactionCounts.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Wrap(
                    spacing: 6,
                    children: reactionCounts.entries.map((e) {
                      return Chip(
                        label: Text('${e.key} ${e.value}'),
                        backgroundColor: Colors.grey.shade100,
                      );
                    }).toList(),
                  ),
                ),

              // 🔸 ปุ่ม reaction / comment
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.thumb_up),
                    onPressed: () {
                      if (currentUser != null) {
                        postProv.likePost(
                          post.id,
                          currentUser.uid,
                          isGroup: post.isGroup,
                        );
                      }
                    },
                  ),
                  Text('${post.likes.length}'),
                  IconButton(
                    icon: const Icon(Icons.thumb_down),
                    onPressed: () {
                      if (currentUser != null) {
                        postProv.dislikePost(
                          post.id,
                          currentUser.uid,
                          isGroup: post.isGroup,
                        );
                      }
                    },
                  ),
                  Text('${post.dislikes.length}'),
                  IconButton(
                    icon: const Icon(Icons.emoji_emotions_outlined),
                    tooltip: 'React',
                    onPressed: () async {
                      if (currentUser == null) return;
                      final emoji = await showModalBottomSheet<String>(
                        context: context,
                        builder: (context) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              children: [
                                for (final e in ['❤️', '😂', '😮', '😢', '😡'])
                                  IconButton(
                                    icon: Text(e,
                                        style: const TextStyle(fontSize: 32)),
                                    onPressed: () =>
                                        Navigator.pop(context, e),
                                  ),
                              ],
                            ),
                          );
                        },
                      );
                      if (emoji != null) {
                        await postProv.addReaction(
                          post.id,
                          currentUser.uid,
                          emoji,
                          isGroup: post.isGroup,
                        );
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.comment_outlined),
                    tooltip: 'Comment',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CommentScreen(
                            postId: post.id,
                            isGroup: post.isGroup,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
