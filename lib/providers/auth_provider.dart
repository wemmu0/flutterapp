import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthState {
  final User? firebaseUser;
  final UserModel? userModel;

  AuthState({this.firebaseUser, this.userModel});

  User? get user => firebaseUser;

  AuthState copyWith({User? firebaseUser, UserModel? userModel}) {
    return AuthState(
      firebaseUser: firebaseUser ?? this.firebaseUser,
      userModel: userModel ?? this.userModel,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _authService;
  late final StreamSubscription<User?> _authSub;

  AuthNotifier(this._authService) : super(AuthState()) {
    // ✅ ฟังการเปลี่ยนสถานะผู้ใช้แบบเรียลไทม์
    _authSub = _authService.authStateChanges.listen((user) async {
      if (user != null) {
        final userModel = await _authService.getUserModel(user.uid);
        if (userModel != null) {
          print('✅ AuthNotifier: โหลด userModel.uid = ${userModel.uid}');
        }
        state = AuthState(firebaseUser: user, userModel: userModel);
      } else {
        state = AuthState(firebaseUser: null, userModel: null);
      }
    });
  }

  /// ✅ ล็อกอิน
  Future<bool> login(String email, String password) async {
    try {
      final result = await _authService.signIn(email: email, password: password);
      if (result == null) {
        return true;
      } else {
        print('Login failed: $result');
        return false;
      }
    } catch (e) {
      print('AuthNotifier.login error: $e');
      return false;
    }
  }

  /// ✅ สมัครสมาชิก
  Future<bool> register(String username, String email, String password) async {
    try {
      await _authService.register(username, email, password);
      return true;
    } catch (e) {
      print('AuthNotifier.register error: $e');
      return false;
    }
  }

  /// ✅ ออกจากระบบ
  Future<void> logout() async {
    await _authService.signOut();
  }

  /// 🆙 อัปโหลดรูปโปรไฟล์ไป Firebase Storage
  Future<String?> _uploadProfileImage(String filePath, String uid) async {
    try {
      final file = File(filePath);
      final ref = FirebaseStorage.instance.ref().child('profile_images/$uid.jpg');
      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('❌ uploadProfileImage error: $e');
      return null;
    }
  }

  /// ✅ อัปเดตโปรไฟล์ (รองรับทุกฟิลด์ + upload รูป)
  Future<void> updateProfile({
    String? username,
    String? bio,
    String? phone,
    String? accountType,
    String? photoUrl,
    bool? isPrivate,
    String? email,
  }) async {
    if (state.firebaseUser != null) {
      final uid = state.firebaseUser!.uid;
      String? finalPhotoUrl = photoUrl;

      // 📸 ถ้า photoUrl เป็น path ในเครื่อง → upload
      if (photoUrl != null && File(photoUrl).existsSync()) {
        final uploadedUrl = await _uploadProfileImage(photoUrl, uid);
        if (uploadedUrl != null) {
          finalPhotoUrl = uploadedUrl;
        }
      }

      await _authService.updateProfile(
        uid,
        username: username,
        bio: bio,
        phone: phone,
        accountType: accountType,
        photoUrl: finalPhotoUrl,
        isPrivate: isPrivate,
      );

      // ✅ โหลดข้อมูลใหม่หลังอัปเดต
      final updatedUserModel = await _authService.getUserModel(uid);
      state = state.copyWith(userModel: updatedUserModel);

      print('✅ Profile updated and state refreshed!');
    }
  }

  /// ✅ โหลดข้อมูล user ใหม่จาก Firestore (ใช้ตอน follow/unfollow หรือ refresh UI)
  Future<void> reloadUser() async {
    try {
      final currentUser = state.firebaseUser;
      if (currentUser == null) return;

      final refreshedUserModel =
          await _authService.getUserModel(currentUser.uid);
      state = state.copyWith(userModel: refreshedUserModel);
      print('✅ reloadUser(): ข้อมูลผู้ใช้โหลดใหม่เรียบร้อย');
    } catch (e) {
      print('❌ reloadUser() error: $e');
    }
  }

  /// ✅ รีเฟรชข้อมูลผู้ใช้ทันที (ใช้คู่กับ Riverpod UI)
  void refreshUser(UserModel updatedModel) {
    state = state.copyWith(userModel: updatedModel);
    print('♻️ refreshUser(): ข้อมูลผู้ใช้รีเฟรชใน state เรียบร้อย');
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }
}

/// ✅ Provider หลัก
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = AuthService();
  return AuthNotifier(authService);
});
