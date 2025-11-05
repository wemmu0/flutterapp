// 🧩 คลาส UserModel ใช้แทนข้อมูลผู้ใช้ (User Profile) ในระบบ
class UserModel {
  // 🆔 รหัสผู้ใช้ (UID) จาก Firebase Authentication
  final String uid;

  // 👤 ชื่อผู้ใช้
  final String username;

  // 🔡 ชื่อผู้ใช้เวอร์ชันตัวพิมพ์เล็ก (ใช้สำหรับค้นหาหรือเทียบชื่อไม่ให้ซ้ำ)
  final String usernameLowercase;

  // 📧 อีเมลของผู้ใช้
  final String email;

  // 🖼️ ลิงก์รูปโปรไฟล์ (อาจไม่มี)
  final String? photoUrl;

  // 🔒 สถานะบัญชีส่วนตัว (true = private / false = public)
  final bool isPrivate;

  // 👥 รายชื่อผู้ที่ติดตามเรา (followers)
  final List<String> followers;

  // 👤 รายชื่อผู้ที่เราติดตาม (following)
  final List<String> following;

  // ✅ ข้อมูลเพิ่มเติมในโปรไฟล์
  final String? bio;         // ข้อความแนะนำตัว
  final String? phone;       // เบอร์โทรศัพท์
  final String? accountType; // ประเภทบัญชี (เช่น “creator”, “business”, “personal”)
  final String? gender;      // เพศของผู้ใช้

  // ✅ Getter สำหรับนับจำนวนผู้ติดตาม / กำลังติดตาม
  int get followersCount => followers.length;
  int get followingCount => following.length;

  // 🔧 Constructor สำหรับสร้างอ็อบเจกต์ UserModel
  UserModel({
    required this.uid,                // รหัสผู้ใช้
    required this.username,           // ชื่อผู้ใช้
    required this.usernameLowercase,  // ชื่อผู้ใช้ตัวพิมพ์เล็ก
    required this.email,              // อีเมล
    this.photoUrl,                    // รูปโปรไฟล์
    this.isPrivate = false,           // ค่าเริ่มต้นคือบัญชีสาธารณะ
    required this.followers,          // รายชื่อผู้ติดตาม
    required this.following,          // รายชื่อที่ติดตาม
    this.bio,                         // ข้อมูลโปรไฟล์เพิ่มเติม
    this.phone,
    this.accountType,
    this.gender,
  });

  /// 🔹 แปลงอ็อบเจกต์ → Map (ใช้สำหรับบันทึกลง Firestore)
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,                                // รหัสผู้ใช้
      'username': username,                      // ชื่อผู้ใช้
      'username_lowercase': usernameLowercase,   // ชื่อผู้ใช้ตัวพิมพ์เล็ก
      'email': email,                            // อีเมล
      'photoUrl': photoUrl,                      // รูปโปรไฟล์
      'isPrivate': isPrivate,                    // สถานะบัญชีส่วนตัว
      'followers': followers,                    // รายชื่อผู้ติดตาม
      'following': following,                    // รายชื่อที่ติดตาม
      'followersCount': followers.length,        // จำนวนผู้ติดตาม
      'followingCount': following.length,        // จำนวนที่ติดตาม
      'bio': bio,                                // ข้อมูลเพิ่มเติม
      'phone': phone,                            // เบอร์โทรศัพท์
      'accountType': accountType,                // ประเภทบัญชี
      'gender': gender,                          // เพศ
    };
  }

  /// 🔹 แปลง Map → อ็อบเจกต์ (ใช้ตอนโหลดข้อมูลจาก Firestore)
  factory UserModel.fromMap(Map<String, dynamic> map, [String? id]) {
    return UserModel(
      uid: map['uid'] ?? id ?? '',                         // UID
      username: map['username'] ?? '',                     // ชื่อผู้ใช้
      usernameLowercase: map['username_lowercase'] ?? '',  // ชื่อผู้ใช้พิมพ์เล็ก
      email: map['email'] ?? '',                           // อีเมล
      photoUrl: map['photoUrl'],                           // รูปโปรไฟล์
      isPrivate: map['isPrivate'] ?? false,                // สถานะบัญชีส่วนตัว
      followers: List<String>.from(map['followers'] ?? []),// แปลง followers ให้เป็น List<String>
      following: List<String>.from(map['following'] ?? []),// แปลง following ให้เป็น List<String>
      bio: map['bio'],                                     // bio
      phone: map['phone'],                                 // เบอร์โทร
      accountType: map['accountType'],                     // ประเภทบัญชี
      gender: map['gender'],                               // เพศ
    );
  }

  /// 🔹 copyWith — สำหรับคัดลอกอ็อบเจกต์เดิมแล้วแก้เฉพาะบางฟิลด์
  UserModel copyWith({
    String? uid,
    String? username,
    String? usernameLowercase,
    String? email,
    String? photoUrl,
    bool? isPrivate,
    List<String>? followers,
    List<String>? following,
    String? bio,
    String? phone,
    String? accountType,
    String? gender,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      usernameLowercase: usernameLowercase ?? this.usernameLowercase,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      isPrivate: isPrivate ?? this.isPrivate,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      bio: bio ?? this.bio,
      phone: phone ?? this.phone,
      accountType: accountType ?? this.accountType,
      gender: gender ?? this.gender,
    );
  }
}
