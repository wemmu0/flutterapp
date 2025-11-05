// นำเข้า Firestore เพื่อใช้ Timestamp และ FieldValue
import 'package:cloud_firestore/cloud_firestore.dart';

// 🧩 คลาส PostModel ใช้เก็บข้อมูลของ "โพสต์" บนหน้า Feed หรือในกลุ่ม
class PostModel {
  // 🆔 รหัสของโพสต์ (ใช้เป็น document ID ใน Firestore)
  final String id;

  // 👤 รหัสผู้ใช้ที่สร้างโพสต์
  final String userId;

  // 🧑‍💻 ชื่อผู้ใช้ที่โพสต์
  final String username;

  // 🖼️ รูปโปรไฟล์ของผู้ใช้ (อาจไม่มี)
  final String? userPhotoUrl;

  // ✍️ เนื้อหาของโพสต์ (ข้อความหลัก)
  final String content;

  // 🖼️ รูปภาพในโพสต์ (อาจไม่มี)
  final String? imageUrl;

  // 🎥 วิดีโอในโพสต์ (อาจไม่มี)
  final String? videoUrl;

  // ⏰ เวลาที่โพสต์ถูกสร้าง (ฝั่ง client)
  final DateTime? createdAt;

  // ❤️ รายชื่อ userId ที่กด "ถูกใจ"
  final List<String> likes;

  // 💢 รายชื่อ userId ที่กด "ไม่ถูกใจ"
  final List<String> dislikes;

  // 😍 รายละเอียดของการแสดงอีโมจิ (reaction ต่าง ๆ)
  final List<Map<String, dynamic>> reactions;

  // 💬 รายชื่อคอมเมนต์ (เก็บเป็น list ของ Map เพื่อรองรับหลายรูปแบบ)
  final List<Map<String, dynamic>> comments;

  // 🆕 สำหรับโพสต์ในกลุ่ม (Group)
  final String? groupId; // รหัสกลุ่มที่โพสต์นี้อยู่ในนั้น
  final bool isGroup;   // true ถ้าโพสต์นี้อยู่ในกลุ่ม

  // 🕒 สำหรับจัดเรียงตามเวลา
  final String? localCreatedAt;      // เวลาที่บันทึกจากเครื่องผู้ใช้ (String)
  final DateTime? serverCreatedAt;   // เวลาที่บันทึกจาก Firestore Server

  // 🧱 Constructor สำหรับสร้างอ็อบเจกต์ PostModel
  PostModel({
    required this.id,
    required this.userId,
    required this.username,
    this.userPhotoUrl,
    required this.content,
    this.imageUrl,
    this.videoUrl,
    this.createdAt,
    required this.likes,
    required this.dislikes,
    this.reactions = const [], // ค่าเริ่มต้นเป็นลิสต์ว่าง
    this.comments = const [],  // ค่าเริ่มต้นเป็นลิสต์ว่าง
    this.groupId,
    this.isGroup = false,      // ถ้าไม่ได้ระบุ จะถือว่าไม่ใช่โพสต์กลุ่ม
    this.localCreatedAt,
    this.serverCreatedAt,
  });

  // 📸 getter mediaUrl — ใช้คืนค่าลิงก์ของรูปหรือวิดีโอ (ถ้ามี)
  String? get mediaUrl {
    if (imageUrl != null && imageUrl!.isNotEmpty) return imageUrl;
    if (videoUrl != null && videoUrl!.isNotEmpty) return videoUrl;
    return null;
  }

  // 📹 getter mediaType — คืนค่าชนิดของสื่อ (image / video / null)
  String? get mediaType {
    if (imageUrl != null && imageUrl!.isNotEmpty) return 'image';
    if (videoUrl != null && videoUrl!.isNotEmpty) return 'video';
    return null;
  }

  // ✅ ฟังก์ชันแปลง Object → Map (เพื่อบันทึกลง Firestore)
  Map<String, dynamic> toMap() {
    return {
      'id': id,                         // รหัสโพสต์
      'userId': userId,                 // ผู้สร้างโพสต์
      'username': username,             // ชื่อผู้ใช้
      'userPhotoUrl': userPhotoUrl,     // รูปโปรไฟล์
      'content': content,               // เนื้อหาโพสต์
      'imageUrl': imageUrl,             // รูปภาพ
      'videoUrl': videoUrl,             // วิดีโอ
      'likes': likes,                   // รายชื่อผู้ที่ถูกใจ
      'dislikes': dislikes,             // รายชื่อผู้ที่ไม่ถูกใจ
      'reactions': reactions,           // ปฏิกิริยา (emojis)
      'comments': comments,             // คอมเมนต์
      'groupId': groupId,               // รหัสกลุ่ม (ถ้ามี)
      'isGroup': isGroup,               // เป็นโพสต์กลุ่มหรือไม่

      // 🕒 จัดการเวลาที่บันทึกใน Firestore
      'localCreatedAt': localCreatedAt, // เวลาที่เครื่องบันทึกไว้
      'serverCreatedAt': serverCreatedAt != null
          ? Timestamp.fromDate(serverCreatedAt!)  // แปลงเป็น Timestamp ถ้ามีค่า
          : FieldValue.serverTimestamp(),         // ถ้าไม่มี ให้ใช้เวลา server ปัจจุบัน
    };
  }

  // ✅ ฟังก์ชัน Factory สำหรับแปลง Map → Object (ตอนดึงข้อมูลจาก Firestore)
  factory PostModel.fromMap(Map<String, dynamic> map, [String? docId]) {
    DateTime? serverDate;

    // 🔍 ตรวจสอบชนิดของเวลา serverCreatedAt และแปลงให้เป็น DateTime
    if (map['serverCreatedAt'] is Timestamp) {
      serverDate = (map['serverCreatedAt'] as Timestamp).toDate();
    } else if (map['serverCreatedAt'] is String) {
      serverDate = DateTime.tryParse(map['serverCreatedAt']);
    }

    return PostModel(
      id: map['id'] ?? docId ?? '',                  // ถ้าไม่มี id ให้ใช้ docId ของ Firestore
      userId: map['userId'] ?? '',                   // รหัสผู้โพสต์
      username: map['username'] ?? 'Unknown',        // ชื่อผู้โพสต์
      userPhotoUrl: map['userPhotoUrl'],             // รูปโปรไฟล์
      content: map['content'] ?? '',                 // เนื้อหาโพสต์
      imageUrl: map['imageUrl'],                     // รูปภาพ
      videoUrl: map['videoUrl'],                     // วิดีโอ
      createdAt: serverDate,                         // เวลาโพสต์
      likes: List<String>.from(map['likes'] ?? []),  // แปลง likes เป็น List<String>
      dislikes: List<String>.from(map['dislikes'] ?? []),
      reactions: List<Map<String, dynamic>>.from(map['reactions'] ?? []),
      comments: List<Map<String, dynamic>>.from(map['comments'] ?? []),
      groupId: map['groupId'],                       // รหัสกลุ่ม
      isGroup: map['isGroup'] ?? (map['groupId'] != null), // ถ้ามี groupId ให้ถือว่าเป็นกลุ่ม
      localCreatedAt: map['localCreatedAt'],         // เวลาเครื่อง
      serverCreatedAt: serverDate,                   // เวลาเซิร์ฟเวอร์
    );
  }

  // 🧩 copyWith — สำหรับคัดลอกโพสต์และแก้ไขเฉพาะบางฟิลด์
  PostModel copyWith({
    String? id,
    String? userId,
    String? username,
    String? userPhotoUrl,
    String? content,
    String? imageUrl,
    String? videoUrl,
    DateTime? createdAt,
    List<String>? likes,
    List<String>? dislikes,
    List<Map<String, dynamic>>? reactions,
    List<Map<String, dynamic>>? comments,
    String? groupId,
    bool? isGroup,
    String? localCreatedAt,
    DateTime? serverCreatedAt,
  }) {
    return PostModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      userPhotoUrl: userPhotoUrl ?? this.userPhotoUrl,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      dislikes: dislikes ?? this.dislikes,
      reactions: reactions ?? this.reactions,
      comments: comments ?? this.comments,
      groupId: groupId ?? this.groupId,
      isGroup: isGroup ?? this.isGroup,
      localCreatedAt: localCreatedAt ?? this.localCreatedAt,
      serverCreatedAt: serverCreatedAt ?? this.serverCreatedAt,
    );
  }
}
