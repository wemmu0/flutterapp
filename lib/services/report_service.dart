import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/report_model.dart';

// 🚨 ReportService — จัดการการส่งรายงานโพสต์ (Report Post)
class ReportService {
  // 🔹 ตัวเชื่อมต่อกับฐานข้อมูล Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 📝 ฟังก์ชันส่งรายงาน (Report)
  /// รับข้อมูลจาก ReportModel แล้วบันทึกลงในคอลเลกชัน 'reports'
  Future<void> submitReport(ReportModel report) async {
    // ✅ สร้างเอกสารใหม่ใน collection 'reports' โดยใช้ report.id เป็นชื่อเอกสาร
    // และบันทึกข้อมูลที่แปลงเป็น Map ผ่านเมธอด toMap()
    await _firestore.collection('reports').doc(report.id).set(report.toMap());
  }
}
