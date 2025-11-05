// คลาส GroupModel ใช้เก็บข้อมูลของ "กลุ่ม (Group)" ในแอป เช่น กลุ่มพูดคุยหรือโพสต์
class GroupModel {
  // รหัสประจำกลุ่ม (เช่น id ของเอกสารใน Firestore)
  final String id;

  // ชื่อของกลุ่ม
  final String name;

  // คำอธิบายเกี่ยวกับกลุ่ม
  final String description;

  // รหัสของผู้ที่เป็นเจ้าของกลุ่ม (คนสร้างกลุ่ม)
  final String ownerId;

  // URL ของรูปภาพปกกลุ่ม (อาจจะไม่มีได้เลยใช้ ?)
  final String? coverImageUrl;

  // สถานะของกลุ่มว่าเป็นสาธารณะ (true) หรือส่วนตัว (false)
  final bool isPublic;

  // รายชื่อสมาชิกทั้งหมดในกลุ่ม (เก็บเป็น List ของ userId)
  final List<String> members;

  // Constructor สำหรับสร้างอ็อบเจกต์ GroupModel ขึ้นมา
  GroupModel({
    required this.id,             // ต้องระบุ id ของกลุ่ม
    required this.name,           // ต้องระบุชื่อกลุ่ม
    required this.description,    // ต้องระบุคำอธิบายกลุ่ม
    required this.ownerId,        // ต้องระบุ id ของเจ้าของกลุ่ม
    this.coverImageUrl,           // รูปภาพปกเป็นค่าส่งเสริม (อาจจะไม่มีได้)
    this.isPublic = true,         // ถ้าไม่ได้กำหนด จะเป็นสาธารณะโดยค่าเริ่มต้น
    required this.members,        // ต้องระบุรายชื่อสมาชิกในกลุ่ม (List ของ String)
  });

  // ฟังก์ชันแปลงอ็อบเจกต์ GroupModel ให้เป็น Map (เหมาะสำหรับบันทึกลงฐานข้อมูล)
  Map<String, dynamic> toMap() {
    return {
      'id': id,                     // เก็บค่า id ของกลุ่ม
      'name': name,                 // เก็บชื่อกลุ่ม
      'description': description,   // เก็บคำอธิบาย
      'ownerId': ownerId,           // เก็บ id ของเจ้าของกลุ่ม
      'coverImageUrl': coverImageUrl, // เก็บ URL ของรูปภาพปก (อาจเป็น null)
      'isPublic': isPublic,         // เก็บสถานะว่าเป็นกลุ่มสาธารณะหรือไม่
      'members': members,           // เก็บรายชื่อสมาชิกทั้งหมดในกลุ่ม
    };
  }

  // ฟังก์ชัน Factory สำหรับสร้าง GroupModel จากข้อมูล Map (เช่น จาก Firestore)
  factory GroupModel.fromMap(Map<String, dynamic> map) {
    return GroupModel(
      id: map['id'],                                // ดึง id ของกลุ่มจาก Map
      name: map['name'],                            // ดึงชื่อกลุ่ม
      description: map['description'],              // ดึงคำอธิบายกลุ่ม
      ownerId: map['ownerId'],                      // ดึง id ของเจ้าของกลุ่ม
      coverImageUrl: map['coverImageUrl'],          // ดึง URL ของรูปภาพปก
      isPublic: map['isPublic'] ?? true,            // ถ้าไม่มีค่า ให้ค่าเริ่มต้นเป็น true
      members: List<String>.from(map['members'] ?? []), // แปลง members เป็น List<String> ถ้าไม่มีให้เป็นลิสต์ว่าง
    );
  }
}
