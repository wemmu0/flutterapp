import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/message_model.dart';

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// ✅ สร้าง chatId เดียวกันสำหรับคู่ผู้ใช้
  String chatId(String uid1, String uid2) {
    return uid1.compareTo(uid2) < 0 ? '${uid1}_$uid2' : '${uid2}_$uid1';
  }

  /// ✅ ส่งข้อความ (รองรับข้อความ รูป วิดีโอ)
  Future<void> sendMessage(MessageModel msg) async {
    final String cId = chatId(msg.fromId, msg.toId);

    final messageData = msg.toMap();

    // ถ้าไม่มีเวลาส่ง (createdAt) ให้ server ใส่ให้
    messageData['createdAt'] ??= FieldValue.serverTimestamp();

    // ✅ บันทึกข้อความ
    await _firestore
        .collection('chats')
        .doc(cId)
        .collection('messages')
        .doc(msg.id)
        .set(messageData, SetOptions(merge: true));

    // ✅ อัปเดตข้อมูลห้องแชตหลัก
    await _firestore.collection('chats').doc(cId).set({
      'chatId': cId,
      'users': [msg.fromId, msg.toId],
      'lastMessage': msg.text?.isNotEmpty == true
          ? msg.text
          : (msg.imageUrl?.isNotEmpty == true
              ? '[📷 รูปภาพ]'
              : (msg.videoUrl?.isNotEmpty == true ? '[🎥 วิดีโอ]' : '')),
      'lastTimestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// ✅ สตรีมข้อความเรียลไทม์
  Stream<List<MessageModel>> streamMessages(String uid1, String uid2) {
    final String cId = chatId(uid1, uid2);
    return _firestore
        .collection('chats')
        .doc(cId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                MessageModel.fromMap(doc.data()))
            .toList());
  }
}
