import 'package:flutter/material.dart';
import '../models/comment_model.dart';

// 🧩 Widget แสดงคอมเมนต์ 1 รายการ โดยรับข้อมูลจาก CommentModel
class CommentWidget extends StatelessWidget {
  // ข้อมูลของคอมเมนต์ (ผู้ใช้, เนื้อหา, เวลา ฯลฯ)
  final CommentModel comment;

  // Constructor รับค่า comment จากภายนอก
  const CommentWidget({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    // 🧱 ใช้ ListTile เพื่อแสดงข้อมูลคอมเมนต์ในรูปแบบเรียบง่าย
    return ListTile(
      // 📝 ส่วนเนื้อหาคอมเมนต์ (ข้อความหลัก)
      title: Text(comment.content),

      // 👤 ส่วนรายละเอียดเพิ่มเติม (ชื่อผู้ใช้ + เวลาโพสต์)
      subtitle: Text('by ${comment.userId} at ${comment.createdAt.toString()}'),
    );
  }
}
