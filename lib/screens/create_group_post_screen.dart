import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';

class CreateGroupPostScreen extends ConsumerStatefulWidget {
  final String groupId;
  final String groupName;
  final String? postId;
  final String? initialContent;
  final String? initialMediaUrl;
  final String? initialMediaType;

  const CreateGroupPostScreen({
    Key? key,
    required this.groupId,
    required this.groupName,
    this.postId,
    this.initialContent,
    this.initialMediaUrl,
    this.initialMediaType,
  }) : super(key: key);

  @override
  ConsumerState<CreateGroupPostScreen> createState() =>
      _CreateGroupPostScreenState();
}

class _CreateGroupPostScreenState extends ConsumerState<CreateGroupPostScreen> {
  final TextEditingController _controller = TextEditingController();
  File? _selectedMedia;
  String? _mediaType;
  String? _oldMediaUrl;
  bool _isPosting = false;

  @override
  void initState() {
    super.initState();
    if (widget.postId != null) {
      _controller.text = widget.initialContent ?? '';
      _oldMediaUrl = widget.initialMediaUrl;
      _mediaType = widget.initialMediaType;
    }
  }

  Future<void> _pickMedia(bool isImage) async {
    final picker = ImagePicker();
    final XFile? picked = isImage
        ? await picker.pickImage(source: ImageSource.gallery)
        : await picker.pickVideo(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() {
      _selectedMedia = File(picked.path);
      _mediaType = isImage ? 'image' : 'video';
    });
  }

  Future<String?> _uploadMediaToStorage(File file, String type) async {
    try {
      final fileName =
          '${DateTime.now().millisecondsSinceEpoch}.${type == 'image' ? 'jpg' : 'mp4'}';
      final ref = FirebaseStorage.instance.ref().child('group_posts/$fileName');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint('❌ error upload media: $e');
      return null;
    }
  }

  Future<void> _submitPost() async {
    final user = ref.read(authProvider).userModel;
    if (user == null) return;

    if (_controller.text.trim().isEmpty &&
        _selectedMedia == null &&
        _oldMediaUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกข้อความหรือเลือกรูป/วิดีโอ')),
      );
      return;
    }

    setState(() => _isPosting = true);

    try {
      String? mediaUrl = _oldMediaUrl;
      if (_selectedMedia != null && _mediaType != null) {
        mediaUrl = await _uploadMediaToStorage(_selectedMedia!, _mediaType!);
      }

      final postData = {
        'groupId': widget.groupId,
        'groupName': widget.groupName,
        'userId': user.uid,
        'username': user.username,
        'userPhotoUrl': user.photoUrl ?? '',
        'content': _controller.text.trim(),
        'createdAt': Timestamp.now(),
        'likes': [],
        'dislikes': [],
        'reactions': [],
        'comments': [],
      };

      if (_mediaType == 'image' && mediaUrl != null) {
        postData['imageUrl'] = mediaUrl;
      }
      if (_mediaType == 'video' && mediaUrl != null) {
        postData['videoUrl'] = mediaUrl;
      }

      if (widget.postId == null) {
        final docRef =
            FirebaseFirestore.instance.collection('group_posts').doc();
        await docRef.set({
          ...postData,
          'postId': docRef.id,
          'reportCount': 0,
        });
      } else {
        await FirebaseFirestore.instance
            .collection('group_posts')
            .doc(widget.postId)
            .update(postData);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('❌ error create/update group post: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('เกิดข้อผิดพลาดในการโพสต์')),
      );
    } finally {
      setState(() => _isPosting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.postId != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: Text(
          isEdit ? 'แก้ไขโพสต์' : 'โพสต์ใน ${widget.groupName}',
          style: const TextStyle(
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
              // 📝 ช่องพิมพ์โพสต์
              TextField(
                controller: _controller,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'เขียนโพสต์ของคุณ...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 🖼️📽️ แสดง media ที่เลือก
              if (_selectedMedia != null || _oldMediaUrl != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: _mediaType == 'image'
                      ? (_selectedMedia != null
                          ? Image.file(_selectedMedia!,
                              height: 200, fit: BoxFit.cover)
                          : Image.network(_oldMediaUrl!,
                              height: 200, fit: BoxFit.cover))
                      : const Icon(Icons.video_library,
                          size: 100, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() {
                    _selectedMedia = null;
                    _mediaType = null;
                    _oldMediaUrl = null;
                  }),
                  child: const Text(
                    'ลบไฟล์ที่เลือก',
                    style: TextStyle(color: Color(0xFF9B72CF)),
                  ),
                ),
              ],

              const SizedBox(height: 8),

              // 📸 ปุ่มเลือกรูป/วิดีโอ
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pickMedia(true),
                      icon: const Icon(Icons.image),
                      label: const Text('เลือกรูปภาพ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9B72CF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _pickMedia(false),
                      icon: const Icon(Icons.videocam),
                      label: const Text('เลือกวิดีโอ'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9B72CF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 🟣 ปุ่มโพสต์
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isPosting ? null : _submitPost,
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
                  child: _isPosting
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEdit ? 'บันทึกการแก้ไข' : 'โพสต์',
                          style: const TextStyle(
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
