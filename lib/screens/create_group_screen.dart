import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';

class CreateGroupScreen extends ConsumerStatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  ConsumerState<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends ConsumerState<CreateGroupScreen> {
  final TextEditingController _groupNameController = TextEditingController();
  File? _groupImageFile;
  bool _isLoading = false;
  bool _uploadingImage = false;

  /// 📸 เลือกรูปกลุ่ม
  void _pickGroupImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() {
        _groupImageFile = File(file.path);
      });
    }
  }

  /// ☁️ อัปโหลดรูปกลุ่มไป Firebase Storage
  Future<String?> _uploadGroupImage(File image) async {
    try {
      setState(() => _uploadingImage = true);
      final ref = FirebaseStorage.instance
          .ref()
          .child('group_images')
          .child('${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(image);
      final url = await ref.getDownloadURL();
      setState(() => _uploadingImage = false);
      return url;
    } catch (e) {
      setState(() => _uploadingImage = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ อัปโหลดรูปไม่สำเร็จ: $e')),
      );
      return null;
    }
  }

  /// ✅ สร้างกลุ่ม
  Future<void> _createGroup() async {
    final groupName = _groupNameController.text.trim();
    if (groupName.isEmpty) return;

    final currentUser = ref.read(authProvider).userModel;
    if (currentUser == null) return;

    setState(() => _isLoading = true);

    try {
      String? imageUrl;
      if (_groupImageFile != null) {
        imageUrl = await _uploadGroupImage(_groupImageFile!);
      }

      await FirebaseFirestore.instance.collection('groups').add({
        'name': groupName,
        'ownerId': currentUser.uid,
        'members': [currentUser.uid],
        'photoUrl': imageUrl ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      _groupNameController.clear();
      _groupImageFile = null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ สร้างกลุ่มสำเร็จ')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ เกิดข้อผิดพลาด: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: const Text(
          'สร้างกลุ่มใหม่',
          style: TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F3FF), Color(0xFFE3D7F7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 📝 ช่องชื่อกลุ่ม
              TextField(
                controller: _groupNameController,
                decoration: InputDecoration(
                  labelText: 'ชื่อกลุ่ม',
                  labelStyle: const TextStyle(color: Color(0xFF9B72CF)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ✅ แสดงรูปที่เลือก
              if (_groupImageFile != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      _groupImageFile!,
                      height: 140,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),

              // 📸 ปุ่มเลือกรูป
              ElevatedButton.icon(
                onPressed: _pickGroupImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text('เลือกรูปกลุ่ม'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9B72CF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 3,
                  shadowColor: Colors.black26,
                ),
              ),

              if (_uploadingImage)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0),
                  child: LinearProgressIndicator(
                    color: Color(0xFF9B72CF),
                  ),
                ),

              const SizedBox(height: 24),

              // 🟣 ปุ่มสร้างกลุ่ม
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createGroup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9B72CF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 4,
                    shadowColor: Colors.black26,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'สร้างกลุ่ม',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
