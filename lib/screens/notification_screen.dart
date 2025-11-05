import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// 🔔 Notification model
class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String type; // ❤️ like | 💬 comment | 😍 reaction | 👥 follow | ✉️ message
  final String? referenceId;
  final Timestamp timestamp;
  final bool isRead;
  final String senderId;
  final String senderName;
  final String? senderPhoto;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.referenceId,
    required this.timestamp,
    required this.isRead,
    required this.senderId,
    required this.senderName,
    this.senderPhoto,
  });

  factory NotificationModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return NotificationModel(
      id: doc.id,
      title: data['title'] ?? 'ไม่มีชื่อเรื่อง',
      body: data['body'] ?? '',
      type: data['type'] ?? 'other',
      referenceId: data['referenceId'],
      timestamp: data['timestamp'] ?? Timestamp.now(),
      isRead: data['isRead'] ?? false,
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? 'ไม่ทราบชื่อ',
      senderPhoto: data['senderPhoto'],
    );
  }
}

/// 🔹 Provider สำหรับ stream ข้อมูลแจ้งเตือนแบบเรียลไทม์
final notificationProvider =
    StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) return const Stream.empty();

  final snapshots = FirebaseFirestore.instance
      .collection('notifications')
      .where('userId', isEqualTo: uid)
      .orderBy('timestamp', descending: true)
      .snapshots();

  return snapshots.map(
    (snapshot) =>
        snapshot.docs.map((doc) => NotificationModel.fromDocument(doc)).toList(),
  );
});

/// 🔹 NotificationScreen — แสดงรายการแจ้งเตือนทั้งหมด
class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  Future<void> markAsRead(String notifId) async {
    await FirebaseFirestore.instance
        .collection('notifications')
        .doc(notifId)
        .update({'isRead': true});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: const Text(
          'การแจ้งเตือน',
          style: TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F3FF), Color(0xFFE3D7F7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: notificationsAsync.when(
          data: (notifications) {
            if (notifications.isEmpty) {
              return const Center(
                child: Text(
                  'ยังไม่มีการแจ้งเตือน 🎉',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              );
            }

            return ListView.separated(
              itemCount: notifications.length,
              separatorBuilder: (_, __) =>
                  const Divider(color: Color(0xFFD6C9F0), indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                final n = notifications[index];

                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    await markAsRead(n.id);

                    // ✅ กำหนดเส้นทางการเปิดหน้าตาม type
                    switch (n.type) {
                      case 'like':
                      case 'comment':
                      case 'reaction':
                        Navigator.pushNamed(
                          context,
                          '/post_detail',
                          arguments: {'postId': n.referenceId},
                        );
                        break;

                      case 'follow':
                        Navigator.pushNamed(
                          context,
                          '/other_profile',
                          arguments: {'userId': n.senderId},
                        );
                        break;

                      case 'message':
                        Navigator.pushNamed(
                          context,
                          '/chat',
                          arguments: {
                            'receiverId': n.senderId,
                            'receiverName': n.senderName,
                            'receiverPhoto': n.senderPhoto,
                          },
                        );
                        break;

                      default:
                        break;
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: n.isRead
                          ? Colors.white
                          : const Color(0xFFE8DEF8), // สีม่วงอ่อนเวลา unread
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundImage: (n.senderPhoto != null &&
                                n.senderPhoto!.isNotEmpty)
                            ? NetworkImage(n.senderPhoto!)
                            : null,
                        backgroundColor: const Color(0xFFD9CFF3),
                        child: (n.senderPhoto == null || n.senderPhoto!.isEmpty)
                            ? const Icon(Icons.person, color: Color(0xFF9B72CF))
                            : null,
                      ),
                      title: Row(
                        children: [
                          _buildTypeIcon(n.type),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              n.title,
                              style: TextStyle(
                                color: const Color(0xFF4A306D),
                                fontWeight: n.isRead
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      subtitle: Text(
                        n.body,
                        style: const TextStyle(color: Colors.black87),
                      ),
                      trailing: Text(
                        _formatTimestamp(n.timestamp),
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: Color(0xFF9B72CF)),
          ),
          error: (error, _) => Center(
            child: Text('❌ เกิดข้อผิดพลาด: $error'),
          ),
        ),
      ),
    );
  }

  /// 🕒 แสดงเวลาที่อ่านง่าย
  static String _formatTimestamp(Timestamp timestamp) {
    final date = timestamp.toDate();
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inMinutes < 1) return 'เมื่อสักครู่';
    if (diff.inMinutes < 60) return '${diff.inMinutes} นาทีที่แล้ว';
    if (diff.inHours < 24) return '${diff.inHours} ชั่วโมงที่แล้ว';
    if (diff.inDays == 1) return 'เมื่อวานนี้';
    return '${date.day}/${date.month}/${date.year}';
  }

  /// 🧩 ไอคอนแสดงประเภทแจ้งเตือน
  Widget _buildTypeIcon(String type) {
    switch (type) {
      case 'like':
        return const Icon(Icons.favorite, color: Colors.pinkAccent, size: 20);
      case 'comment':
        return const Icon(Icons.chat_bubble, color: Colors.blueAccent, size: 20);
      case 'reaction':
        return const Icon(Icons.emoji_emotions, color: Colors.orange, size: 20);
      case 'follow':
        return const Icon(Icons.person_add, color: Colors.green, size: 20);
      case 'message':
        return const Icon(Icons.message, color: Colors.purple, size: 20);
      default:
        return const Icon(Icons.notifications, color: Colors.grey, size: 20);
    }
  }
}
