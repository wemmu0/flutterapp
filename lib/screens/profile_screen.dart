import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/post_widget.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final userModel = authState.userModel;
    final firebaseUser = authState.user;

    final isOwner =
        firebaseUser != null && userModel != null && firebaseUser.uid == userModel.uid;
    final isFollower = userModel?.followers?.contains(firebaseUser?.uid) ?? false;

    final posts = ref.watch(postProvider);
    final myPosts = firebaseUser == null
        ? []
        : posts.where((p) => p.userId == firebaseUser.uid).toList();

    final followersCount = userModel?.followersCount ?? 0;
    final followingCount = userModel?.followingCount ?? 0;
    final isPrivate = userModel?.isPrivate ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: const Color(0xFFF5F3FF),
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: const Text(
          'โปรไฟล์ของฉัน',
          style: TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Color(0xFF9B72CF)),
            tooltip: 'แก้ไขโปรไฟล์',
            onPressed: () async {
              await Navigator.pushNamed(context, '/edit_profile');
              await ref.read(authProvider.notifier).reloadUser();
            },
          ),
        ],
      ),
      body: firebaseUser == null
          ? const Center(child: Text('❌ กรุณาเข้าสู่ระบบ'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 🟣 Avatar
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: const Color(0xFFD9CFF3),
                    backgroundImage: (userModel?.photoUrl != null &&
                            userModel!.photoUrl!.isNotEmpty)
                        ? NetworkImage(userModel.photoUrl!)
                        : null,
                    child: (userModel?.photoUrl == null ||
                            userModel!.photoUrl!.isEmpty)
                        ? const Icon(Icons.person, size: 55, color: Color(0xFF9B72CF))
                        : null,
                  ),
                  const SizedBox(height: 12),

                  // 🪪 Username
                  Text(
                    userModel?.username ?? 'Unknown',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4A306D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    firebaseUser.email ?? '',
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),

                  // 📝 Bio
                  if (userModel?.bio != null && userModel!.bio!.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          userModel.bio!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ),

                  // 🔐 สถานะบัญชี
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isPrivate ? Icons.lock : Icons.public,
                        color: const Color(0xFF9B72CF),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isPrivate ? 'บัญชีส่วนตัว' : 'บัญชีสาธารณะ',
                        style: const TextStyle(
                          color: Color(0xFF9B72CF),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 📊 จำนวนโพสต์ / ผู้ติดตาม / ที่ติดตาม
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildCountColumn('โพสต์', myPosts.length),
                        _buildCountColumn('ผู้ติดตาม', followersCount),
                        _buildCountColumn('กำลังติดตาม', followingCount),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: Color(0xFFD6C9F0)),

                  // 📝 โพสต์ของฉัน
                  if (isPrivate && !isOwner && !isFollower)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Text(
                        'บัญชีนี้เป็นส่วนตัว 🔒\nติดตามเพื่อดูโพสต์ของผู้ใช้คนนี้',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  else if (myPosts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Text(
                        'ยังไม่มีโพสต์',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  else
                    Column(
                      children: myPosts
                          .map((post) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: PostWidget(post: post),
                              ))
                          .toList(),
                    ),
                ],
              ),
            ),
    );
  }

  /// 📊 Widget สำหรับแสดงจำนวน
  Widget _buildCountColumn(String label, int count) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF4A306D),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 13),
        ),
      ],
    );
  }
}
