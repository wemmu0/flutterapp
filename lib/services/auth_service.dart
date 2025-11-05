import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// ✅ สมัครสมาชิกใหม่
  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    String address = '',
    String phone = '',
  }) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'username': name,
        'username_lowercase': name.toLowerCase(), // 👈 เพิ่มตรงนี้
        'email': email,
        'address': address,
        'phone': phone,
        'bio': '',
        'photoUrl': '',
        'accountType': 'public',
        'isPrivate': false,
        'followers': [],
        'following': [],
        'createdAt': Timestamp.now(),
      });

      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return "เกิดข้อผิดพลาดขณะสมัครสมาชิก";
    }
  }

  /// ✅ เข้าสู่ระบบ
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return "เกิดข้อผิดพลาดขณะเข้าสู่ระบบ";
    }
  }

  /// ✅ ออกจากระบบ
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// ✅ ผู้ใช้ปัจจุบัน
  User? get currentUser => _auth.currentUser;

  /// ✅ stream ติดตามสถานะล็อกอิน
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// ✅ ดึงข้อมูลผู้ใช้จาก Firestore
  Future<UserModel?> getUserModel(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data()!, doc.id);
    }
    return null;
  }

  /// 🆙 อัปโหลดรูปโปรไฟล์ไป Firebase Storage แล้วส่ง URL กลับ
  Future<String?> uploadProfileImage(File imageFile, String uid) async {
    try {
      final fileRef = _storage
          .ref()
          .child('profile_images/$uid/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await fileRef.putFile(imageFile);
      final downloadUrl = await fileRef.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('❌ uploadProfileImage error: $e');
      return null;
    }
  }

  /// ✅ อัปเดตโปรไฟล์ (รองรับ bio / phone / accountType / รูป / isPrivate)
  Future<void> updateProfile(
    String uid, {
    String? username,
    String? bio,
    String? phone,
    String? accountType,
    String? photoUrl,
    bool? isPrivate,
    File? newImageFile,
  }) async {
    final Map<String, dynamic> data = {};

    if (username != null) {
      data['username'] = username;
      data['username_lowercase'] = username.toLowerCase(); // 👈 เพิ่มตรงนี้ตอนเปลี่ยนชื่อ
    }
    if (bio != null) data['bio'] = bio;
    if (phone != null) data['phone'] = phone;
    if (accountType != null) data['accountType'] = accountType;
    if (isPrivate != null) data['isPrivate'] = isPrivate;

    // 📸 ถ้ามีการเลือกรูปใหม่ → upload → เก็บ URL
    if (newImageFile != null) {
      final uploadedUrl = await uploadProfileImage(newImageFile, uid);
      if (uploadedUrl != null) {
        data['photoUrl'] = uploadedUrl;
      }
    } else if (photoUrl != null) {
      data['photoUrl'] = photoUrl;
    }

    if (data.isNotEmpty) {
      await _firestore.collection('users').doc(uid).update(data);
      print('✅ updateProfile(): ข้อมูลผู้ใช้ถูกอัปเดตสำเร็จ');
    }
  }

  /// ✅ สมัครแบบย่อ ใช้ใน AuthNotifier
  Future<void> register(String username, String email, String password) async {
    await signUp(name: username, email: email, password: password);
  }
}
