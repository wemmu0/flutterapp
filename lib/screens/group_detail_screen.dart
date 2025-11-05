import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/post_widget.dart';
import 'edit_group_screen.dart';
import '../screens/create_group_post_screen.dart';

class GroupDetailScreen extends ConsumerWidget {
  final String groupId;
  final String groupName;
  final String? groupPhoto;

  const GroupDetailScreen({
    super.key,
    required this.groupId,
    required this.groupName,
    this.groupPhoto,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authProvider).userModel;
    final groupRef =
        FirebaseFirestore.instance.collection('groups').doc(groupId);

    final groupPostsStream = FirebaseFirestore.instance
        .collection('group_posts')
        .where('groupId', isEqualTo: groupId)
        .orderBy('createdAt', descending: true)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: Text(
          groupName,
          style: const TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          StreamBuilder<DocumentSnapshot>(
            stream: groupRef.snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox();
              final data = snapshot.data!.data() as Map<String, dynamic>?;
              final ownerId = data?['ownerId'];
              if (ownerId == currentUser?.uid) {
                return IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF9B72CF)),
                  tooltip: 'แก้ไขกลุ่ม',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditGroupScreen(groupId: groupId),
                      ),
                    );
                  },
                );
              }
              return const SizedBox();
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F3FF), Color(0xFFE3D7F7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<DocumentSnapshot>(
          stream: groupRef.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF9B72CF)),
              );
            }

            final data = snapshot.data?.data() as Map<String, dynamic>?;
            if (data == null) {
              return const Center(
                child: Text('❌ ไม่พบข้อมูลกลุ่ม'),
              );
            }

            final members = List<String>.from(data['members'] ?? []);
            final isMember =
                currentUser != null && members.contains(currentUser.uid);

            return Column(
              children: [
                // 📸 Header กลุ่ม
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: (groupPhoto != null &&
                                groupPhoto!.isNotEmpty)
                            ? NetworkImage(groupPhoto!)
                            : null,
                        backgroundColor: const Color(0xFFD9CFF3),
                        child: (groupPhoto == null || groupPhoto!.isEmpty)
                            ? const Icon(Icons.group,
                                size: 40, color: Color(0xFF9B72CF))
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          groupName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF9B72CF),
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          if (currentUser == null) return;
                          if (isMember) {
                            await groupRef.update({
                              'members':
                                  FieldValue.arrayRemove([currentUser.uid]),
                            });
                          } else {
                            await groupRef.update({
                              'members':
                                  FieldValue.arrayUnion([currentUser.uid]),
                            });
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              isMember ? Colors.grey[400] : const Color(0xFF9B72CF),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                        ),
                        child: Text(isMember ? 'ออกจากกลุ่ม' : 'เข้าร่วม'),
                      ),
                    ],
                  ),
                ),

                // 🧑‍🤝‍🧑 รายชื่อสมาชิก
                if (members.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'สมาชิกกลุ่ม',
                        style: TextStyle(
                          color: Color(0xFF9B72CF),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: members.map((memberId) {
                        return FutureBuilder<DocumentSnapshot>(
                          future: FirebaseFirestore.instance
                              .collection('users')
                              .doc(memberId)
                              .get(),
                          builder: (context, userSnap) {
                            if (!userSnap.hasData ||
                                !userSnap.data!.exists) {
                              return const SizedBox.shrink();
                            }
                            final userData =
                                userSnap.data!.data() as Map<String, dynamic>;
                            final username =
                                userData['username'] ?? 'ไม่ระบุ';
                            final photoUrl = userData['photoUrl'] ?? '';

                            return SizedBox(
                              width: 70,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundImage: photoUrl.isNotEmpty
                                        ? NetworkImage(photoUrl)
                                        : null,
                                    backgroundColor: const Color(0xFFD9CFF3),
                                    child: photoUrl.isEmpty
                                        ? const Icon(Icons.person,
                                            size: 24, color: Color(0xFF9B72CF))
                                        : null,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    username,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  ),
                ],

                const Divider(height: 1, color: Color(0xFFBDADEA)),

                // 📝 ปุ่มโพสต์
                if (isMember)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CreateGroupPostScreen(
                                groupId: groupId,
                                groupName: groupName,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.post_add),
                        label: const Text('โพสต์ในกลุ่มนี้'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF9B72CF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                      ),
                    ),
                  ),

                // 📢 ถ้ายังไม่เป็นสมาชิก
                if (!isMember)
                  const Expanded(
                    child: Center(
                      child: Text(
                        '📢 เข้าร่วมกลุ่มเพื่อดูโพสต์',
                        style:
                            TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      key: ValueKey(groupId),
                      stream: groupPostsStream,
                      builder: (context, postSnap) {
                        if (postSnap.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator(
                                  color: Color(0xFF9B72CF)));
                        }

                        if (postSnap.hasError) {
                          return const Center(
                            child:
                                Text('❌ เกิดข้อผิดพลาดในการโหลดโพสต์'),
                          );
                        }

                        if (!postSnap.hasData ||
                            postSnap.data!.docs.isEmpty) {
                          return const Center(
                            child: Text(
                              'ยังไม่มีโพสต์ในกลุ่มนี้ 📝',
                              style: TextStyle(
                                  fontSize: 16, color: Colors.grey),
                            ),
                          );
                        }

                        final posts = postSnap.data!.docs
                            .map((doc) => PostWidget.fromGroupDoc(doc))
                            .toList();

                        return ListView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          children: posts,
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
