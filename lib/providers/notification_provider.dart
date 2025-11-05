import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

/// ✅ Provider หลัก สำหรับ Stream การแจ้งเตือนของผู้ใช้แบบเรียลไทม์
final notificationProvider = StreamProvider.autoDispose<List<NotificationModel>>((ref) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    // ❌ ไม่มีผู้ใช้ล็อกอิน → ไม่มี stream
    return const Stream.empty();
  }

  // ✅ ดึง stream แจ้งเตือนของ user คนนั้น
  final service = NotificationService();
  return service.streamUserNotifications(user.uid);
});

/// ✅ Provider สำหรับเรียกใช้งานฟังก์ชันส่งแจ้งเตือน
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
