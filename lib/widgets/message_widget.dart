import 'package:flutter/material.dart';
import '../models/message_model.dart';

// 💬 Widget แสดงข้อความ (Message) แต่ละรายการในห้องแชท
class MessageWidget extends StatelessWidget {
  // 🧩 ตัวแปรเก็บข้อมูลของข้อความ (text, image, video, timestamp ฯลฯ)
  final MessageModel msg;

  // 🔹 ตัวแปรระบุว่าข้อความนี้เป็นของผู้ใช้เองหรือไม่
  final bool isMine;

  const MessageWidget({super.key, required this.msg, this.isMine = false});

  @override
  Widget build(BuildContext context) {
    // 🧱 Align ใช้จัดตำแหน่งข้อความให้อยู่ซ้ายหรือขวาตามว่าเป็นข้อความของเราไหม
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.all(8), // ระยะห่างภายใน bubble
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8), // ระยะห่างระหว่าง bubble
        decoration: BoxDecoration(
          color: isMine ? Colors.blue[200] : Colors.grey[300], // สีพื้นหลังแตกต่างตามผู้ส่ง
          borderRadius: BorderRadius.circular(8), // มุมโค้งของ bubble
        ),

        // 📦 ภายใน bubble แสดงเนื้อหาข้อความ / รูป / วิดีโอ / เวลา
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start, // จัดแนวข้อความ
          children: [
            // 📝 แสดงข้อความถ้ามี
            if (msg.text != null) Text(msg.text!),

            // 🖼️ แสดงรูปถ้ามี imageUrl
            if (msg.imageUrl != null)
              Image.network(msg.imageUrl!),

            // 🎥 แสดงข้อความบอกว่ามีวิดีโอ (ในอนาคตอาจเปลี่ยนเป็น VideoPlayer)
            if (msg.videoUrl != null)
              Text('Video: ${msg.videoUrl!}'),

            // ⏰ แสดงเวลาส่งข้อความ
            Text(
              msg.createdAt.toString(),
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
