// สร้างคลาสชื่อ CommentModel เพื่อเก็บข้อมูลของคอมเมนต์
class CommentModel {
  // รหัสของคอมเมนต์ (เช่น id ของเอกสารใน Firestore)
  final String id;

  // รหัสของโพสต์ที่คอมเมนต์นี้อยู่ใต้โพสต์นั้น
  final String postId;

  // รหัสของผู้ใช้ที่เป็นคนเขียนคอมเมนต์
  final String userId;

  // ข้อความเนื้อหาคอมเมนต์
  final String content;

  // วันที่และเวลาที่คอมเมนต์ถูกสร้าง (ชนิดข้อมูล DateTime)
  final DateTime createdAt;

  // Constructor สำหรับรับค่ามาเพื่อสร้างอ็อบเจกต์ CommentModel
  CommentModel({
    required this.id,         // ต้องใส่ค่า id
    required this.postId,     // ต้องใส่ค่า postId
    required this.userId,     // ต้องใส่ค่า userId
    required this.content,    // ต้องใส่ค่า content
    required this.createdAt,  // ต้องใส่ค่า createdAt
  });

  // แปลงข้อมูลของ CommentModel ให้เป็น Map (เหมาะสำหรับบันทึกลงฐานข้อมูล)
  Map<String, dynamic> toMap() {
    return {
      'id': id,                                   // เก็บค่า id
      'postId': postId,                           // เก็บค่า postId
      'userId': userId,                           // เก็บค่า userId
      'content': content,                         // เก็บข้อความคอมเมนต์
      'createdAt': createdAt.toIso8601String(),   // แปลงวันที่ให้เป็น String ในรูปแบบ ISO8601
    };
  }

  // สร้างอ็อบเจกต์ CommentModel จาก Map (เหมาะสำหรับดึงข้อมูลจากฐานข้อมูล)
  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      id: map['id'],                              // ดึงค่า id จาก Map
      postId: map['postId'],                      // ดึงค่า postId จาก Map
      userId: map['userId'],                      // ดึงค่า userId จาก Map
      content: map['content'],                    // ดึงข้อความคอมเมนต์จาก Map
      createdAt: DateTime.parse(map['createdAt']),// แปลง String วันที่กลับมาเป็น DateTime
    );
  }
}
