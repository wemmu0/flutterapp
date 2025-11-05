import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';

class EditGroupScreen extends ConsumerStatefulWidget {
  final String groupId;

  const EditGroupScreen({super.key, required this.groupId});

  @override
  ConsumerState<EditGroupScreen> createState() => _EditGroupScreenState();
}

class _EditGroupScreenState extends ConsumerState<EditGroupScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  String? _groupPhotoUrl;
  File? _newImage;
  bool _isLoading = false;
  bool _isDeleting = false;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;
  late Animation<double> _trashFlyAnim;

  @override
  void initState() {
    super.initState();
    _loadGroupData();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _scaleAnim = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOutBack),
    );

    _trashFlyAnim = Tween<double>(begin: 0.0, end: -100.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadGroupData() async {
    final doc = await FirebaseFirestore.instance
        .collection('groups')
        .doc(widget.groupId)
        .get();
    if (doc.exists) {
      final data = doc.data()!;
      _nameController.text = data['name'] ?? '';
      setState(() {
        _groupPhotoUrl = data['photoUrl'];
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _newImage = File(picked.path);
      });
    }
  }

  Future<void> _saveGroupChanges() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกชื่อกลุ่ม')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? updatedPhotoUrl = _groupPhotoUrl;

      if (_newImage != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('group_photos/${widget.groupId}.jpg');
        await ref.putFile(_newImage!);
        updatedPhotoUrl = await ref.getDownloadURL();
      }

      await FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.groupId)
          .update({
        'name': _nameController.text.trim(),
        'photoUrl': updatedPhotoUrl ?? '',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ อัปเดตกลุ่มสำเร็จ')),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ เกิดข้อผิดพลาด: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteGroup() async {
    try {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.groupId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🗑️ กลุ่มถูกลบเรียบร้อย')),
      );

      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ ลบกลุ่มไม่สำเร็จ: $e')),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('ยืนยันการลบกลุ่ม'),
        content: const Text('คุณแน่ใจหรือไม่ที่จะลบกลุ่มนี้? ข้อมูลทั้งหมดจะถูกลบถาวร'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'ยกเลิก',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
            child: const Text('ลบ'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isDeleting = true);
      await _animController.forward();
      await Future.delayed(const Duration(milliseconds: 400));
      await _deleteGroup();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authProvider).userModel;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: const Text(
          'แก้ไขกลุ่ม',
          style: TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Color(0xFF9B72CF)),
            onPressed: _isLoading ? null : _saveGroupChanges,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F3FF), Color(0xFFE3D7F7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF9B72CF)))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: const Color(0xFFD9CFF3),
                        backgroundImage: _newImage != null
                            ? FileImage(_newImage!)
                            : (_groupPhotoUrl != null &&
                                    _groupPhotoUrl!.isNotEmpty)
                                ? NetworkImage(_groupPhotoUrl!)
                                    as ImageProvider
                                : null,
                        child: (_groupPhotoUrl == null && _newImage == null)
                            ? const Icon(Icons.camera_alt,
                                size: 40, color: Color(0xFF9B72CF))
                            : null,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'ชื่อกลุ่ม',
                        labelStyle:
                            const TextStyle(color: Color(0xFF9B72CF)),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 🔥 ปุ่มลบพร้อมแอนิเมชัน
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('groups')
                          .doc(widget.groupId)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox();
                        final data =
                            snapshot.data!.data() as Map<String, dynamic>;
                        final ownerId = data['ownerId'];

                        if (ownerId == currentUser?.uid) {
                          return AnimatedBuilder(
                            animation: _animController,
                            builder: (context, child) {
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  Transform.scale(
                                    scale: _scaleAnim.value,
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        onPressed: _isDeleting
                                            ? null
                                            : _confirmDelete,
                                        icon: const Icon(Icons.delete,
                                            color: Colors.white),
                                        label: const Text(
                                          'ลบกลุ่ม',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.redAccent,
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(25),
                                          ),
                                          elevation: 3,
                                          shadowColor: Colors.redAccent
                                              .withOpacity(0.4),
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_isDeleting)
                                    Transform.translate(
                                      offset:
                                          Offset(0, _trashFlyAnim.value),
                                      child: const Icon(Icons.delete,
                                          color: Colors.redAccent, size: 48),
                                    ),
                                ],
                              );
                            },
                          );
                        } else {
                          return const SizedBox();
                        }
                      },
                    ),

                    const SizedBox(height: 30),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'สมาชิกในกลุ่ม',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF9B72CF),
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('groups')
                          .doc(widget.groupId)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const CircularProgressIndicator(
                              color: Color(0xFF9B72CF));
                        }

                        final data =
                            snapshot.data!.data() as Map<String, dynamic>;
                        final members =
                            List<String>.from(data['members'] ?? []);

                        if (members.isEmpty) {
                          return const Text('ยังไม่มีสมาชิกในกลุ่ม');
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: members.length,
                          itemBuilder: (context, index) {
                            final memberId = members[index];
                            return FutureBuilder<DocumentSnapshot>(
                              future: FirebaseFirestore.instance
                                  .collection('users')
                                  .doc(memberId)
                                  .get(),
                              builder: (context, userSnap) {
                                if (!userSnap.hasData) {
                                  return const ListTile(
                                      title: Text('Loading...'));
                                }

                                final userData = userSnap.data!.data()
                                    as Map<String, dynamic>?;
                                final username =
                                    userData?['username'] ?? 'Unknown';
                                final photoUrl = userData?['photoUrl'] ?? '';

                                return ListTile(
                                  leading: CircleAvatar(
                                    backgroundImage: photoUrl.isNotEmpty
                                        ? NetworkImage(photoUrl)
                                        : null,
                                    backgroundColor:
                                        const Color(0xFFD9CFF3),
                                    child: photoUrl.isEmpty
                                        ? const Icon(Icons.person,
                                            color: Color(0xFF9B72CF))
                                        : null,
                                  ),
                                  title: Text(username),
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
