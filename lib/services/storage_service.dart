import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

// ☁️ StorageService — จัดการการอัปโหลดไฟล์ขึ้น Firebase Storage
class StorageService {
  // 🔹 ตัวเชื่อมต่อ Firebase Storage
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ✅ ฟังก์ชันอัปโหลดไฟล์ขึ้น Firebase Storage
  // ใช้ named parameters เพื่อให้เข้าใจง่ายเวลาเรียกใช้งาน
  // เช่น uploadFile(file: myFile, path: 'profile_images')
  Future<String?> uploadFile({
    required File file,   // 📄 ไฟล์ที่ต้องการอัปโหลด
    required String path, // 📂 โฟลเดอร์ปลายทางใน Storage
  }) async {
    try {
      // 🆔 สร้างชื่อไฟล์ไม่ซ้ำด้วย UUID
      String id = const Uuid().v4();

      // 📍 อ้างอิงตำแหน่งที่จะบันทึกไฟล์ใน Storage
      Reference ref = _storage.ref().child('$path/$id');

      // 📤 เริ่มการอัปโหลดไฟล์
      UploadTask uploadTask = ref.putFile(file);

      // ⏳ รอจนกว่าอัปโหลดเสร็จสิ้น
      TaskSnapshot snapshot = await uploadTask;

      // 🔗 ดึง URL สำหรับดาวน์โหลดไฟล์นั้นกลับมา
      String url = await snapshot.ref.getDownloadURL();

      // ✅ คืนค่า URL ให้ผู้เรียกใช้งาน (เช่น บันทึกใน Firestore)
      return url;
    } catch (e) {
      // ❌ หากเกิดข้อผิดพลาดระหว่างอัปโหลด ให้แสดงข้อความใน console
      print('StorageService.uploadFile error: $e');
      return null;
    }
  }
}
