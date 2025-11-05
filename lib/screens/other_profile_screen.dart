import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/post_provider.dart';
import '../../widgets/post_widget.dart';
import '../../services/notification_service.dart';

class OtherProfileScreen extends ConsumerStatefulWidget {
  final UserModel user;

  const OtherProfileScreen({super.key, required this.user});

  @override
  ConsumerState<OtherProfileScreen> createState() => _OtherProfileScreenState();
}

class _OtherProfileScreenState extends ConsumerState<OtherProfileScreen> {
  bool _isLoading = false;
  late List<String> localFollowers;

  @override
  void initState() {
    super.initState();
    localFollowers = List.from(widget.user.followers);
  }

  /// ✅ ฟังก์ชันติดตาม / เลิกติดตาม
  Future<void> _toggleFollow(UserModel targetUser) async {
    final authNotifier = ref.read(authProvider.notifier);
    final currentUser = ref.read(authProvider).userModel;

    if (currentUser == null || currentUser.uid.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('กรุณาเข้าสู่ระบบก่อน')));
      return;
    }

    if (currentUser.uid == targetUser.uid) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('คุณไม่สามารถติดตามตัวเองได้')));
      return;
    }

    final isFollowing = localFollowers.contains(currentUser.uid);
    final targetRef =
        FirebaseFirestore.instance.collection('users').doc(targetUser.uid);
    final currentRef =
        FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

    setState(() => _isLoading = true);

    try {
      if (isFollowing) {
        await Future.wait([
          targetRef.update({'followers': FieldValue.arrayRemove([currentUser.uid])}),
          currentRef.update({'following': FieldValue.arrayRemove([targetUser.uid])}),
        ]);
        setState(() => localFollowers.remove(currentUser.uid));
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('เลิกติดตามแล้ว')));
      } else {
        await Future.wait([
          targetRef.update({'followers': FieldValue.arrayUnion([currentUser.uid])}),
          currentRef.update({'following': FieldValue.arrayUnion([targetUser.uid])}),
        ]);
        setState(() => localFollowers.add(currentUser.uid));

        await NotificationService().sendFollowNotification(
          targetUserId: targetUser.uid,
          senderId: currentUser.uid,
          senderName: currentUser.username,
          senderPhoto: currentUser.photoUrl,
        );

        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('ติดตามสำเร็จ ✅')));
      }

      await authNotifier.reloadUser();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('เกิดข้อผิดพลาด: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authProvider).userModel;
    final posts = ref.watch(postProvider);

    final isOwner = currentUser?.uid == widget.user.uid;
    final isFollower =
        currentUser != null && localFollowers.contains(currentUser.uid);

    final userPosts = posts.where((p) => p.userId == widget.user.uid).toList();
    final canViewPosts = !widget.user.isPrivate || isOwner || isFollower;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: Text(
          '@${widget.user.username}',
          style: const TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🟣 รูปโปรไฟล์
            CircleAvatar(
              radius: 55,
              backgroundImage: widget.user.photoUrl != null &&
                      widget.user.photoUrl!.isNotEmpty
                  ? NetworkImage(widget.user.photoUrl!)
                  : null,
              backgroundColor: const Color(0xFFD9CFF3),
              child: (widget.user.photoUrl == null ||
                      widget.user.photoUrl!.isEmpty)
                  ? const Icon(Icons.person, size: 55, color: Color(0xFF9B72CF))
                  : null,
            ),
            const SizedBox(height: 10),

            // ชื่อผู้ใช้
            Text(
              widget.user.username,
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4A306D)),
            ),
            const SizedBox(height: 4),
            Text(widget.user.email,
                style: const TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 8),

            // bio
            if (widget.user.bio != null && widget.user.bio!.isNotEmpty)
              Text(
                widget.user.bio!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
            const SizedBox(height: 16),

            // followers / following
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildCountColumn('ผู้ติดตาม', localFollowers.length),
                _buildCountColumn('กำลังติดตาม', widget.user.followingCount),
              ],
            ),
            const SizedBox(height: 20),

            // ปุ่มติดตาม / ส่งข้อความ
            if (currentUser != null && !isOwner)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _isLoading ? null : () => _toggleFollow(widget.user),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isFollower ? Colors.grey : const Color(0xFF9B72CF),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            isFollower ? 'กำลังติดตาม' : 'ติดตาม',
                            style: const TextStyle(color: Colors.white),
                          ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/chat',
                        arguments: {
                          'receiverId': widget.user.uid,
                          'receiverName': widget.user.username,
                          'receiverPhoto': widget.user.photoUrl,
                        },
                      );
                    },
                    icon: const Icon(Icons.message_outlined,
                        color: Color(0xFF9B72CF)),
                    label: const Text('ส่งข้อความ',
                        style: TextStyle(color: Color(0xFF9B72CF))),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF9B72CF)),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25)),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 24),
            const Divider(color: Color(0xFFD6C9F0)),

            // 🔹 แสดงโพสต์
            if (!canViewPosts)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.lock, size: 40, color: Colors.grey),
                    SizedBox(height: 10),
                    Text('บัญชีนี้เป็นส่วนตัว 🔒',
                        style: TextStyle(fontSize: 16, color: Colors.grey)),
                    Text('ติดตามเพื่อดูโพสต์ของเขาได้เลย!',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            else if (userPosts.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Text('ยังไม่มีโพสต์',
                    style: TextStyle(color: Colors.grey, fontSize: 16)),
              )
            else
              Column(
                children:
                    userPosts.map((post) => PostWidget(post: post)).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountColumn(String label, int count) {
    return Column(
      children: [
        Text('$count',
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4A306D))),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
