// นำเข้าแพ็กเกจ cloud_firestore เพื่อใช้ Timestamp ของ Firestore
import 'package:cloud_firestore/cloud_firestore.dart';

// คลาส MessageModel ใช้เก็บข้อมูลของ "ข้อความ (Message)" ที่ส่งในแชท
class MessageModel {
  // รหัสของข้อความ (เช่น document ID ของ Firestore)
  final String id;

  // รหัสของผู้ส่งข้อความ
  final String fromId;

  // รหัสของผู้รับข้อความ
  final String toId;

  // ข้อความตัวอักษร (อาจเป็น null ถ้าเป็นรูปภาพหรือวิดีโอ)
  final String? text;

  // ลิงก์รูปภาพที่แนบมาในข้อความ (อาจไม่มี)
  final String? imageUrl;

  // ลิงก์วิดีโอที่แนบมาในข้อความ (อาจไม่มี)
  final String? videoUrl;

  // วันที่และเวลาที่สร้างข้อความ (ชนิดข้อมูล DateTime)
  final DateTime createdAt;

  // Constructor สำหรับสร้างอ็อบเจกต์ MessageModel
  MessageModel({
    required this.id,         // ต้องระบุ id
    required this.fromId,     // ต้องระบุ id ของผู้ส่ง
    required this.toId,       // ต้องระบุ id ของผู้รับ
    this.text,                // เนื้อความข้อความ (อาจว่าง)
    this.imageUrl,            // URL ของรูปภาพ (อาจว่าง)
    this.videoUrl,            // URL ของวิดีโอ (อาจว่าง)
    required this.createdAt,  // วันที่เวลาที่ส่งข้อความ
  });

  /// ✅ ฟังก์ชันแปลงข้อมูล MessageModel ให้เป็น Map สำหรับบันทึกลง Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,                                // รหัสข้อความ
      'fromId': fromId,                        // ผู้ส่ง
      'toId': toId,                            // ผู้รับ
      'text': text ?? '',                      // ถ้า text ไม่มีค่าให้เป็น string ว่าง
      'imageUrl': imageUrl ?? '',              // ถ้า imageUrl ไม่มีค่าให้เป็น string ว่าง
      'videoUrl': videoUrl ?? '',              // ถ้า videoUrl ไม่มีค่าให้เป็น string ว่าง
      'createdAt': Timestamp.fromDate(createdAt), // แปลง DateTime เป็น Timestamp ของ Firestore
    };
  }

  /// ✅ ฟังก์ชัน factory สำหรับโหลดข้อมูลจาก Firestore กลับมาเป็น MessageModel
  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] ?? '',                    // ถ้าไม่มีค่าให้เป็น string ว่าง
      fromId: map['fromId'] ?? '',            // ดึงรหัสผู้ส่ง
      toId: map['toId'] ?? '',                // ดึงรหัสผู้รับ
      text: map['text'] ?? '',                // ดึงข้อความ
      imageUrl: map['imageUrl'] ?? '',        // ดึง URL รูปภาพ
      videoUrl: map['videoUrl'] ?? '',        // ดึง URL วิดีโอ
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate() // ถ้าเป็น Timestamp ให้แปลงเป็น DateTime
          : DateTime.tryParse(map['createdAt'] ?? '') // ถ้าเป็น String ให้พยายามแปลงเป็น DateTime
              ?? DateTime.now(),                      // ถ้าแปลงไม่ได้ให้ใช้เวลาปัจจุบันแทน
    );
  }
}
