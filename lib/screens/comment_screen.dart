import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/auth_provider.dart';

class CommentScreen extends ConsumerStatefulWidget {
  final String postId;
  final bool isGroup;

  const CommentScreen({
    super.key,
    required this.postId,
    this.isGroup = false,
  });

  @override
  ConsumerState<CommentScreen> createState() => _CommentScreenState();
}

class _CommentScreenState extends ConsumerState<CommentScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isSending = false;

  // 🗨️ ฟังก์ชันนี้ใช้สำหรับเพิ่มความคิดเห็นใหม่ลงในโพสต์
  Future<void> _addComment() async {
    final user = ref.read(authProvider).user; // อ่านข้อมูลผู้ใช้ที่ล็อกอินอยู่
    if (user == null || _controller.text.trim().isEmpty) return; // ถ้าไม่มีข้อความหรือผู้ใช้ -> ไม่ทำงาน

    setState(() => _isSending = true); // แสดงสถานะกำลังส่ง (แสดงวงกลมโหลด)

    try {
      final commentText = _controller.text.trim(); // ตัดช่องว่างข้อความคอมเมนต์
      final collectionName = widget.isGroup ? 'group_posts' : 'posts'; // ตรวจว่าเป็นโพสต์กลุ่มหรือโพสต์ทั่วไป
      final postRef = FirebaseFirestore.instance
          .collection(collectionName)
          .doc(widget.postId); // อ้างอิงเอกสารโพสต์ใน Firestore

      // 📥 ดึงข้อมูลผู้ใช้จาก Firestore เพื่อใช้ในคอมเมนต์
      final userSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final userData = userSnap.data();
      final username = userData?['username'] ?? 'Unknown';
      final photoUrl = userData?['photoUrl'] ?? '';

      // 💾 เพิ่มคอมเมนต์ลงใน array "comments" ของโพสต์
      await postRef.update({
        'comments': FieldValue.arrayUnion([
          {
            'userId': user.uid,
            'username': username,
            'userPhotoUrl': photoUrl,
            'text': commentText,
            'createdAt': DateTime.now().toIso8601String(),
          }
        ]),
      });

      _controller.clear(); // เคลียร์ช่องพิมพ์ข้อความหลังส่งสำเร็จ
    } catch (e) {
      // ⚠️ กรณีเกิดข้อผิดพลาด ให้แจ้งเตือนผู้ใช้ด้วย SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed to add comment: $e')),
      );
    } finally {
      setState(() => _isSending = false); // ปิดสถานะกำลังส่ง
    }
  }

  @override
  Widget build(BuildContext context) {
    // 📡 กำหนด collection และ stream สำหรับดึงข้อมูลโพสต์ (เพื่ออัปเดตคอมเมนต์แบบเรียลไทม์)
    final collectionName = widget.isGroup ? 'group_posts' : 'posts';
    final postStream = FirebaseFirestore.instance
        .collection(collectionName)
        .doc(widget.postId)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        // 🔹 ส่วนหัวของหน้าจอคอมเมนต์
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        title: const Text(
          'Comments',
          style: TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
      ),

      // 🟣 ส่วนเนื้อหาหลักของหน้าคอมเมนต์
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F3FF), Color(0xFFE3D7F7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // 💬 แสดงรายการคอมเมนต์ทั้งหมดของโพสต์
            Expanded(
              child: StreamBuilder<DocumentSnapshot>(
                stream: postStream, // ฟังการเปลี่ยนแปลงของโพสต์ (เช่น เมื่อมีคอมเมนต์ใหม่)
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Center(child: Text('No comments yet.'));
                  }

                  // 📄 ดึงข้อมูลโพสต์และรายการคอมเมนต์
                  final data =
                      snapshot.data!.data() as Map<String, dynamic>? ?? {};
                  final comments =
                      List<Map<String, dynamic>>.from(data['comments'] ?? []);

                  if (comments.isEmpty) {
                    return const Center(child: Text('No comments yet.'));
                  }

                  // 🕒 เรียงคอมเมนต์จากใหม่ไปเก่า
                  comments.sort((a, b) {
                    final aTime = DateTime.tryParse(a['createdAt'] ?? '') ?? DateTime.now();
                    final bTime = DateTime.tryParse(b['createdAt'] ?? '') ?? DateTime.now();
                    return bTime.compareTo(aTime);
                  });

                  // 🧩 แสดงคอมเมนต์แต่ละรายการใน ListView
                  return ListView.builder(
                    itemCount: comments.length,
                    itemBuilder: (context, index) {
                      final comment = comments[index];
                      final username = comment['username'] ?? 'Unknown';
                      final photoUrl = comment['userPhotoUrl'] ?? '';
                      final text = comment['text'] ?? '';
                      final createdAt = DateTime.tryParse(comment['createdAt'] ?? '');

                      return Container(
                        margin:
                            const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
                        padding:
                            const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 3,
                              offset: const Offset(1, 2),
                            )
                          ],
                        ),
                        child: ListTile(
                          // 🔹 แสดงรูปโปรไฟล์ผู้แสดงความคิดเห็น
                          leading: CircleAvatar(
                            backgroundImage: photoUrl.isNotEmpty
                                ? NetworkImage(photoUrl)
                                : null,
                            backgroundColor: const Color(0xFFDCC8F7),
                            child: photoUrl.isEmpty
                                ? const Icon(Icons.person,
                                    color: Colors.white)
                                : null,
                          ),
                          // 🔹 ชื่อผู้ใช้
                          title: Text(
                            username,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF7B4FC9),
                              fontSize: 15,
                            ),
                          ),
                          // 🔹 เนื้อหาคอมเมนต์
                          subtitle: Text(
                            text,
                            style: const TextStyle(fontSize: 14),
                          ),
                          // 🔹 เวลาโพสต์คอมเมนต์
                          trailing: createdAt != null
                              ? Text(
                                  '${createdAt.hour}:${createdAt.minute.toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                )
                              : null,
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // 🖊️ ส่วนกล่องพิมพ์ข้อความสำหรับเพิ่มคอมเมนต์ใหม่
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0E9FF),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: const Offset(0, -1),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // ช่องพิมพ์คอมเมนต์
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: 'เขียนความคิดเห็น...',
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    // ปุ่มส่งคอมเมนต์
                    IconButton(
                      icon: _isSending
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(
                              Icons.send,
                              color: Color(0xFF9B72CF),
                            ),
                      onPressed: _isSending ? null : _addComment,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
