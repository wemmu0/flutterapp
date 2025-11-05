// นำเข้าแพ็กเกจ Firestore เพื่อใช้จัดการ Timestamp ของเวลา
import 'package:cloud_firestore/cloud_firestore.dart';

/// 🔔 คลาส NotificationModel — ใช้เก็บข้อมูลของ “การแจ้งเตือน (Notification)” แบบเรียลไทม์
class NotificationModel {
  /// 🆔 รหัสเอกสารของการแจ้งเตือนใน Firestore
  final String id;

  /// 📝 ข้อความหัวเรื่อง (title) และรายละเอียดของแจ้งเตือน (body)
  final String title;
  final String body;

  /// 🕒 วันที่และเวลาที่แจ้งเตือนถูกสร้างขึ้น
  final DateTime timestamp;

  /// 🟡 สถานะว่า “อ่านแล้วหรือยัง” (true = อ่านแล้ว, false = ยังไม่อ่าน)
  final bool read;

  /// 👤 ข้อมูลของผู้ส่งแจ้งเตือน
  final String senderId;       // รหัสผู้ส่ง
  final String senderName;     // ชื่อผู้ส่ง
  final String? senderPhoto;   // รูปโปรไฟล์ของผู้ส่ง (อาจไม่มีได้)

  /// 📌 ประเภทของแจ้งเตือน เช่น "post", "chat", "follow", หรือ "other"
  final String type;

  /// 🧭 referenceId — ใช้อ้างอิงเพิ่มเติม เช่น:
  /// - postId เมื่อเป็นแจ้งเตือนเกี่ยวกับโพสต์
  /// - chatId เมื่อเป็นแจ้งเตือนข้อความแชท
  final String? referenceId;

  // 🔧 Constructor สำหรับสร้างอ็อบเจกต์ NotificationModel ใหม่
  NotificationModel({
    required this.id,            // ต้องมี id ของแจ้งเตือน
    required this.title,         // ต้องมีหัวเรื่อง
    required this.body,          // ต้องมีข้อความรายละเอียด
    required this.timestamp,     // ต้องมีวันและเวลา
    required this.senderId,      // ต้องมี id ของผู้ส่ง
    required this.senderName,    // ต้องมีชื่อของผู้ส่ง
    this.senderPhoto,            // รูปผู้ส่ง (อาจไม่มี)
    this.read = false,           // ค่าเริ่มต้นคือ “ยังไม่อ่าน”
    required this.type,          // ต้องมีประเภทแจ้งเตือน
    this.referenceId,            // อ้างอิงเพิ่มเติม (อาจไม่มี)
  });

  /// ✅ factory จาก Firestore → Object
  /// ใช้เวลาดึงข้อมูลจาก Firestore แล้วต้องการสร้างอ็อบเจกต์ NotificationModel
  factory NotificationModel.fromMap(Map<String, dynamic> map, String id) {
    return NotificationModel(
      id: id,                                   // รหัสเอกสาร Firestore
      title: map['title'] ?? '',                // หัวข้อแจ้งเตือน
      body: map['body'] ?? '',                  // ข้อความแจ้งเตือน
      timestamp: (map['timestamp'] is Timestamp)
          ? (map['timestamp'] as Timestamp).toDate() // ถ้าเป็น Timestamp → แปลงเป็น DateTime
          : DateTime.now(),                        // ถ้าไม่มี timestamp → ใช้เวลาปัจจุบัน
      read: map['read'] ?? false,               // ถ้ายังไม่อ่าน → false
      senderId: map['senderId'] ?? '',          // ดึง id ผู้ส่ง
      senderName: map['senderName'] ?? 'ไม่ทราบชื่อ', // ดึงชื่อผู้ส่ง ถ้าไม่มีแสดง “ไม่ทราบชื่อ”
      senderPhoto: map['senderPhoto'],          // รูปผู้ส่ง (อาจเป็น null)
      type: map['type'] ?? 'other',             // ประเภทของแจ้งเตือน ถ้าไม่มีให้เป็น "other"
      referenceId: map['referenceId'],          // postId / chatId หรืออื่นๆ
    );
  }

  /// ✅ แปลงจาก Object → Map (ใช้ตอนบันทึกข้อมูลลง Firestore)
  Map<String, dynamic> toMap() {
    return {
      'title': title,                            // หัวข้อแจ้งเตือน
      'body': body,                              // ข้อความแจ้งเตือน
      'timestamp': Timestamp.fromDate(timestamp),// แปลง DateTime → Timestamp
      'read': read,                              // สถานะการอ่าน
      'senderId': senderId,                      // รหัสผู้ส่ง
      'senderName': senderName,                  // ชื่อผู้ส่ง
      'senderPhoto': senderPhoto,                // รูปผู้ส่ง (อาจเป็น null)
      'type': type,                              // ประเภทของแจ้งเตือน
      'referenceId': referenceId,                // รหัสอ้างอิงเพิ่มเติม (ถ้ามี)
    };
  }
}
