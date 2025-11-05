// 🧩 คลาส ReportModel ใช้เก็บข้อมูล "การรายงานโพสต์" (Report Post)
class ReportModel {
  // 🆔 รหัสของรายงาน (id เอกสารใน Firestore)
  final String id;

  // 📄 รหัสของโพสต์ที่ถูกแจ้งรายงาน
  final String postId;

  // 👤 รหัสของผู้ที่เป็นคนรายงานโพสต์นั้น
  final String reporterId;

  // 📝 เหตุผลที่รายงาน (เช่น “โพสต์ไม่เหมาะสม”, “สแปม” ฯลฯ)
  final String reason;

  // 🕒 วันที่และเวลาที่สร้างรายงาน
  final DateTime createdAt;

  // 🔧 Constructor สำหรับสร้างอ็อบเจกต์ ReportModel
  ReportModel({
    required this.id,           // ต้องมี id ของรายงาน
    required this.postId,       // ต้องมี id ของโพสต์ที่ถูกแจ้ง
    required this.reporterId,   // ต้องมี id ของผู้รายงาน
    required this.reason,       // ต้องมีเหตุผลในการรายงาน
    required this.createdAt,    // ต้องมีเวลาที่สร้างรายงาน
  });

  // ✅ แปลงอ็อบเจกต์ → Map (สำหรับบันทึกลง Firestore หรือฐานข้อมูล)
  Map<String, dynamic> toMap() {
    return {
      'id': id,                                 // รหัสของรายงาน
      'postId': postId,                         // รหัสโพสต์ที่ถูกรายงาน
      'reporterId': reporterId,                 // รหัสของผู้รายงาน
      'reason': reason,                         // เหตุผลการรายงาน
      'createdAt': createdAt.toIso8601String(), // แปลง DateTime เป็น String ISO8601
    };
  }

  // ✅ แปลง Map → อ็อบเจกต์ (ใช้ตอนดึงข้อมูลจาก Firestore)
  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: map['id'],                            // รหัสรายงาน
      postId: map['postId'],                    // รหัสโพสต์
      reporterId: map['reporterId'],            // ผู้รายงาน
      reason: map['reason'],                    // เหตุผลรายงาน
      createdAt: DateTime.parse(map['createdAt']), // แปลง String → DateTime
    );
  }
}
