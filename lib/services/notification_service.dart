import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 📡 ดึงแจ้งเตือนของผู้ใช้แบบเรียลไทม์
  Stream<List<NotificationModel>> streamUserNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return NotificationModel.fromMap(data, doc.id);
      }).toList();
    });
  }

  /// ✨ ฟังก์ชันกลาง: ส่งแจ้งเตือนทั่วไป
  Future<void> sendNotification({
    required String userId, // คนที่จะได้รับแจ้งเตือน
    required String senderId, // คนที่กระทำ
    required String senderName,
    String? senderPhoto,
    required String title,
    required String body,
    required String type, // เช่น like / comment / follow / message / reaction
    String? referenceId, // postId / chatId / userId
  }) async {
    // ❌ ไม่ส่งแจ้งเตือนให้ตัวเอง
    if (userId == senderId) return;

    try {
      await _firestore.collection('notifications').add({
        'userId': userId,
        'senderId': senderId,
        'senderName': senderName,
        'senderPhoto': senderPhoto ?? '',
        'title': title,
        'body': body,
        'type': type,
        'referenceId': referenceId,
        'isRead': false, // ✅ ใช้ชื่อเดียวกับ NotificationScreen
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error sending notification: $e');
    }
  }

  /// ❤️ แจ้งเตือนเมื่อมีการกดถูกใจ
  Future<void> sendLikeNotification({
    required String postOwnerId,
    required String senderId,
    required String senderName,
    String? senderPhoto,
    required String postId,
  }) async {
    await sendNotification(
      userId: postOwnerId,
      senderId: senderId,
      senderName: senderName,
      senderPhoto: senderPhoto,
      title: '❤️ มีคนถูกใจโพสต์ของคุณ',
      body: '$senderName กดถูกใจโพสต์ของคุณ',
      type: 'like',
      referenceId: postId,
    );
  }

  /// 💬 แจ้งเตือนเมื่อมีการคอมเมนต์
  Future<void> sendCommentNotification({
    required String postOwnerId,
    required String senderId,
    required String senderName,
    String? senderPhoto,
    required String commentText,
    required String postId,
  }) async {
    await sendNotification(
      userId: postOwnerId,
      senderId: senderId,
      senderName: senderName,
      senderPhoto: senderPhoto,
      title: '💬 มีคนคอมเมนต์โพสต์ของคุณ',
      body: '$senderName: $commentText',
      type: 'comment',
      referenceId: postId,
    );
  }

  /// 😍 แจ้งเตือนเมื่อมีการแสดงอารมณ์ (Reaction)
  Future<void> sendReactionNotification({
    required String postOwnerId,
    required String senderId,
    required String senderName,
    String? senderPhoto,
    required String postId,
    required String emoji,
  }) async {
    await sendNotification(
      userId: postOwnerId,
      senderId: senderId,
      senderName: senderName,
      senderPhoto: senderPhoto,
      title: '😍 มีคนแสดงอารมณ์ในโพสต์ของคุณ',
      body: '$senderName ส่ง $emoji ให้โพสต์ของคุณ',
      type: 'reaction',
      referenceId: postId,
    );
  }

  /// 👥 แจ้งเตือนเมื่อมีคนติดตาม
  Future<void> sendFollowNotification({
    required String targetUserId,
    required String senderId,
    required String senderName,
    String? senderPhoto,
  }) async {
    await sendNotification(
      userId: targetUserId,
      senderId: senderId,
      senderName: senderName,
      senderPhoto: senderPhoto,
      title: '👥 มีผู้ติดตามใหม่',
      body: '$senderName เริ่มติดตามคุณแล้ว',
      type: 'follow',
    );
  }

  /// ✉️ แจ้งเตือนเมื่อมีข้อความใหม่
  Future<void> sendMessageNotification({
    required String receiverId,
    required String senderId,
    required String senderName,
    String? senderPhoto,
    required String text,
    required String chatId,
  }) async {
    await sendNotification(
      userId: receiverId,
      senderId: senderId,
      senderName: senderName,
      senderPhoto: senderPhoto,
      title: '✉️ ข้อความใหม่จาก $senderName',
      body: text.isEmpty ? 'ส่งรูปภาพหรือวิดีโอ' : text,
      type: 'message',
      referenceId: chatId,
    );
  }

  /// 📬 เปลี่ยนสถานะเป็น "อ่านแล้ว"
  Future<void> markAsRead(String notifId) async {
    try {
      await _firestore.collection('notifications').doc(notifId).update({
        'isRead': true, // ✅ ชื่อฟิลด์ตรงกับ NotificationScreen
      });
    } catch (e) {
      print('❌ markAsRead error: $e');
    }
  }

  /// 🗑️ ลบแจ้งเตือน
  Future<void> deleteNotification(String notifId) async {
    try {
      await _firestore.collection('notifications').doc(notifId).delete();
    } catch (e) {
      print('❌ deleteNotification error: $e');
    }
  }
}
