import 'package:flutter/material.dart';
import '../models/notification_model.dart';

// 🔔 Widget แสดงรายการแจ้งเตือน (Notification) แต่ละอัน
class NotificationItem extends StatelessWidget {
  // 📩 ข้อมูลแจ้งเตือนจาก NotificationModel
  final NotificationModel notification;

  // 👉 ฟังก์ชัน callback ที่จะทำงานเมื่อผู้ใช้แตะรายการ (ใช้เปิดหน้าโพสต์/แชทที่เกี่ยวข้อง)
  final VoidCallback? onTap;

  const NotificationItem({
    Key? key,
    required this.notification,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ ตรวจสอบว่ามีรูปโปรไฟล์ของผู้ส่งหรือไม่ (กัน error กรณีเป็น null หรือว่าง)
    final hasPhoto = notification.senderPhoto != null &&
        notification.senderPhoto!.isNotEmpty;

    // 🧱 ใช้ ListTile แสดงข้อมูลแจ้งเตือนแบบแถวเดียว
    return ListTile(
      // 🔹 แสดงรูปโปรไฟล์ผู้ส่ง (หรือไอคอนเริ่มต้นถ้าไม่มีรูป)
      leading: CircleAvatar(
        backgroundImage: hasPhoto ? NetworkImage(notification.senderPhoto!) : null,
        child: !hasPhoto
            ? const Icon(Icons.person, color: Colors.grey)
            : null,
      ),

      // 🔹 ส่วนชื่อผู้ส่งและหัวข้อแจ้งเตือน
      title: Text(
        '${notification.senderName} • ${notification.title}',
        style: TextStyle(
          fontWeight: notification.read
              ? FontWeight.normal  // ถ้าอ่านแล้ว น้ำหนักตัวอักษรปกติ
              : FontWeight.bold,   // ถ้ายังไม่อ่าน แสดงตัวหนา
        ),
      ),

      // 🔹 เนื้อหาข้อความแจ้งเตือน
      subtitle: Text(notification.body),

      // 🔹 เวลาที่แจ้งเตือน (เช่น “2 นาทีที่แล้ว”)
      trailing: Text(
        _formatTime(context, notification.timestamp),
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),

      // 🔹 เปลี่ยนสีพื้นหลังตามสถานะอ่าน/ยังไม่อ่าน
      tileColor:
          notification.read ? Colors.white : Colors.blue.withOpacity(0.05),

      // 🔹 เมื่อแตะรายการ ให้เรียกฟังก์ชัน onTap (ถ้ามี)
      onTap: onTap,
    );
  }

  /// 🔹 ฟังก์ชันช่วยแปลงเวลาให้อ่านง่าย (ไทย ๆ เช่น "5 นาทีที่แล้ว")
  String _formatTime(BuildContext context, DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time); // คำนวณเวลาที่ผ่านไป

    if (diff.inMinutes < 1) return 'เมื่อสักครู่';
    if (diff.inMinutes < 60) return '${diff.inMinutes} นาทีที่แล้ว';
    if (diff.inHours < 24) return '${diff.inHours} ชั่วโมงที่แล้ว';
    if (diff.inDays == 1) return 'เมื่อวานนี้';
    return TimeOfDay.fromDateTime(time).format(context); // แสดงเวลา HH:mm
  }
}
