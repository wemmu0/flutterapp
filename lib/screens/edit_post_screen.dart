import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/post_model.dart';
import '../../providers/post_provider.dart';
import '../../providers/auth_provider.dart';
import 'package:video_player/video_player.dart';

class EditPostScreen extends ConsumerStatefulWidget {
  final PostModel post;
  final bool isGroup;

  const EditPostScreen({
    super.key,
    required this.post,
    this.isGroup = false,
  });

  @override
  ConsumerState<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends ConsumerState<EditPostScreen> {
  late TextEditingController _controller;
  File? _newMediaFile;
  bool _isSaving = false;
  VideoPlayerController? _videoController;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.post.content);

    if (widget.post.mediaType == 'video' &&
        widget.post.imageUrl != null &&
        widget.post.imageUrl!.isNotEmpty) {
      _videoController = VideoPlayerController.network(widget.post.imageUrl!)
        ..initialize().then((_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  /// ✅ ให้เลือกทั้งภาพหรือวิดีโอ
  Future<void> _pickNewMedia() async {
    final picker = ImagePicker();
    final picked = await picker.pickMedia(); // เลือกได้ทั้งภาพหรือวิดีโอ
    if (picked != null) {
      setState(() {
        _newMediaFile = File(picked.path);
      });
    }
  }

  Future<void> _updatePost() async {
    final content = _controller.text.trim();
    if (content.isEmpty && _newMediaFile == null) return;

    setState(() => _isSaving = true);

    try {
      final currentUser = ref.read(authProvider).user;
      if (currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('กรุณาเข้าสู่ระบบก่อนแก้ไขโพสต์')),
        );
        return;
      }

      if (currentUser.uid != widget.post.userId) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('คุณไม่มีสิทธิ์แก้ไขโพสต์นี้')),
        );
        return;
      }

      await ref.read(postProvider.notifier).editPost(
            widget.post,
            content,
            newFile: _newMediaFile,
            isGroup: widget.isGroup,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ อัปเดตโพสต์เรียบร้อยแล้ว')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ ไม่สามารถแก้ไขโพสต์ได้: $e')),
      );
    } finally {
      setState(() => _isSaving = false);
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
          'แก้ไขโพสต์',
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
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 📝 เนื้อหาโพสต์
              TextField(
                controller: _controller,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'แก้ไขข้อความของคุณ...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 🔹 แสดงสื่อเดิม
              if (widget.post.imageUrl != null &&
                  widget.post.imageUrl!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.post.mediaType == 'video'
                          ? 'วิดีโอเดิม:'
                          : 'รูปภาพเดิม:',
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    widget.post.mediaType == 'video'
                        ? AspectRatio(
                            aspectRatio:
                                _videoController?.value.aspectRatio ?? 16 / 9,
                            child: _videoController != null &&
                                    _videoController!.value.isInitialized
                                ? Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      VideoPlayer(_videoController!),
                                      IconButton(
                                        icon: Icon(
                                          _videoController!.value.isPlaying
                                              ? Icons.pause_circle_filled
                                              : Icons.play_circle_fill,
                                          size: 48,
                                          color: Colors.white,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _videoController!.value.isPlaying
                                                ? _videoController!.pause()
                                                : _videoController!.play();
                                          });
                                        },
                                      ),
                                    ],
                                  )
                                : const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              widget.post.imageUrl!,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ],
                ),

              // 🔹 แสดงสื่อใหม่ที่เลือก
              if (_newMediaFile != null) ...[
                const SizedBox(height: 16),
                const Text(
                  'สื่อใหม่ที่เลือก:',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 8),
                _newMediaFile!.path.endsWith('.mp4')
                    ? Container(
                        height: 200,
                        color: Colors.black12,
                        child: const Center(
                            child: Icon(Icons.video_library,
                                color: Colors.purple, size: 60)),
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_newMediaFile!,
                            height: 200, fit: BoxFit.cover),
                      ),
              ],

              const SizedBox(height: 24),

              // 🔹 ปุ่มเปลี่ยนสื่อ
              ElevatedButton.icon(
                onPressed: _pickNewMedia,
                icon: const Icon(Icons.image),
                label: const Text('เปลี่ยนรูปหรือวิดีโอ'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB26CF4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // 🔹 ปุ่มบันทึก
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _updatePost,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5CF6),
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
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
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
}
