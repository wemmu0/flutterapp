import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

// 👤 UserService — จัดการข้อมูลผู้ใช้ เช่น ค้นหา, ติดตาม, เลิกติดตาม
class UserService {
  // 🧩 ตัวเชื่อมต่อฐานข้อมูล Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// 🔍 ค้นหาผู้ใช้จากชื่อ (username)
  /// ใช้ where แบบ range query เพื่อค้นหาชื่อที่ขึ้นต้นด้วย keyword
  Future<List<UserModel>> searchUsers(String keyword) async {
    // ดึงข้อมูลจาก collection 'users' ที่ username อยู่ในช่วง keyword ถึง keyword+z
    QuerySnapshot snap = await _firestore
        .collection('users')
        .where('username', isGreaterThanOrEqualTo: keyword)
        .where('username', isLessThan: keyword + 'z')
        .get();

    // แปลงเอกสาร Firestore เป็น List<UserModel>
    return snap.docs
        .map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  /// 🤝 ฟังก์ชัน "ติดตาม" (Follow User)
  /// เพิ่ม UID ของผู้ที่ถูกติดตามเข้าไปใน following ของเรา
  /// และเพิ่ม UID ของเราลงใน followers ของอีกฝ่าย
  Future<void> followUser(String myUid, String targetUid) async {
    DocumentReference meRef = _firestore.collection('users').doc(myUid);
    DocumentReference targetRef = _firestore.collection('users').doc(targetUid);

    // เพิ่ม targetUid เข้าใน list following ของเรา
    await meRef.update({
      'following': FieldValue.arrayUnion([targetUid])
    });

    // เพิ่ม myUid เข้าใน list followers ของผู้ถูกติดตาม
    await targetRef.update({
      'followers': FieldValue.arrayUnion([myUid])
    });
  }

  /// 🚫 ฟังก์ชัน "เลิกติดตาม" (Unfollow User)
  /// ลบ UID ของอีกฝ่ายออกจาก following ของเรา
  /// และลบ UID ของเราจาก followers ของอีกฝ่าย
  Future<void> unfollowUser(String myUid, String targetUid) async {
    DocumentReference meRef = _firestore.collection('users').doc(myUid);
    DocumentReference targetRef = _firestore.collection('users').doc(targetUid);

    // ลบ targetUid ออกจาก list following ของเรา
    await meRef.update({
      'following': FieldValue.arrayRemove([targetUid])
    });

    // ลบ myUid ออกจาก list followers ของผู้ถูกเลิกติดตาม
    await targetRef.update({
      'followers': FieldValue.arrayRemove([myUid])
    });
  }
}
