import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _accountTypeController = TextEditingController();

  File? _imageFile;
  bool _isSaving = false;
  bool _isPrivate = false;

  @override
  void initState() {
    super.initState();
    final userModel = ref.read(authProvider).userModel;
    if (userModel != null) {
      _usernameController.text = userModel.username ?? '';
      _bioController.text = userModel.bio ?? '';
      _emailController.text = userModel.email ?? '';
      _phoneController.text = userModel.phone ?? '';
      _accountTypeController.text = userModel.accountType ?? 'public';
      _isPrivate = userModel.isPrivate ?? false;
    }
  }

  void _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    final authNotifier = ref.read(authProvider.notifier);
    setState(() => _isSaving = true);

    try {
      await authNotifier.updateProfile(
        username: _usernameController.text.trim().isNotEmpty
            ? _usernameController.text.trim()
            : null,
        bio: _bioController.text.trim().isNotEmpty
            ? _bioController.text.trim()
            : null,
        email: _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
        phone: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        accountType: _accountTypeController.text.trim().isNotEmpty
            ? _accountTypeController.text.trim()
            : null,
        isPrivate: _isPrivate,
        photoUrl: _imageFile?.path,
      );

      await authNotifier.reloadUser();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ อัปเดตโปรไฟล์สำเร็จ')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ อัปเดตไม่สำเร็จ: $e')),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userModel = ref.watch(authProvider).userModel;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: const Text(
          'แก้ไขโปรไฟล์',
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
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundImage: _imageFile != null
                      ? FileImage(_imageFile!)
                      : (userModel?.photoUrl != null &&
                              userModel!.photoUrl!.isNotEmpty)
                          ? NetworkImage(userModel.photoUrl!)
                          : null,
                  backgroundColor: const Color(0xFFD9CFF3),
                  child: _imageFile == null &&
                          (userModel?.photoUrl == null ||
                              userModel!.photoUrl!.isEmpty)
                      ? const Icon(Icons.camera_alt,
                          size: 40, color: Color(0xFF9B72CF))
                      : null,
                ),
              ),
              const SizedBox(height: 20),

              _buildTextField('ชื่อผู้ใช้', _usernameController),
              _buildTextField('เกี่ยวกับฉัน', _bioController),
              _buildTextField('อีเมล', _emailController,
                  keyboardType: TextInputType.emailAddress),
              _buildTextField('เบอร์โทร', _phoneController,
                  keyboardType: TextInputType.phone),

              // 🔹 Dropdown "ประเภทบัญชี"
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: DropdownButtonFormField<String>(
                  value: _accountTypeController.text.isNotEmpty
                      ? _accountTypeController.text
                      : 'public',
                  decoration: InputDecoration(
                    labelText: 'ประเภทบัญชี',
                    labelStyle:
                        const TextStyle(color: Color(0xFF9B72CF)),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'public', child: Text('บัญชีสาธารณะ 🌍')),
                    DropdownMenuItem(
                        value: 'private', child: Text('บัญชีส่วนตัว 🔒')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _accountTypeController.text = value!;
                      _isPrivate = (value == 'private');
                    });
                  },
                ),
              ),

              const SizedBox(height: 24),

              // 🟣 ปุ่มบันทึก อยู่ใต้ dropdown โดยตรง
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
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
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'บันทึกการแก้ไข',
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

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color(0xFF9B72CF)),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
