import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import '../../providers/auth_provider.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();
  String? receiverId;

  @override
  void didChangeDependencies() {
    // 📌 ฟังก์ชันนี้ใช้ดึงค่า receiverId (UID ของผู้รับ) 
    // จาก arguments ที่ส่งมาจากหน้าอื่น (เช่น จากแจ้งเตือนหรือหน้ารายชื่อ)
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    setState(() {
      receiverId = args?['receiverId'];
    });
  }

  String _getChatId(String uid1, String uid2) =>
      // 🔹 สร้างรหัส chatId สำหรับระบุห้องแชทระหว่างผู้ใช้สองคน (ไม่ซ้ำ)
      uid1.hashCode <= uid2.hashCode ? '$uid1\_$uid2' : '$uid2\_$uid1';

  Future<void> _sendMessage(
      {String? text, String? mediaUrl, String? mediaType}) async {
    // 💬 ฟังก์ชันนี้ใช้ส่งข้อความหรือไฟล์แนบ (รูป / วิดีโอ)
    // โดยจะบันทึกข้อมูลลงใน Firestore และอัปเดตข้อมูลล่าสุดของห้องแชท
    final currentUser = ref.read(authProvider).userModel;
    if (currentUser == null || receiverId == null) return;
    if ((text == null || text.trim().isEmpty) && mediaUrl == null) return;

    final chatId = _getChatId(currentUser.uid, receiverId!);
    final message = {
      'senderId': currentUser.uid,
      'receiverId': receiverId,
      'text': text ?? '',
      'mediaUrl': mediaUrl ?? '',
      'mediaType': mediaType ?? '',
      'timestamp': FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add(message);

    await FirebaseFirestore.instance.collection('chats').doc(chatId).set({
      'chatId': chatId,
      'users': [currentUser.uid, receiverId],
      'lastMessage':
          text ?? (mediaType == 'image' ? '[📷 รูปภาพ]' : '[🎥 วิดีโอ]'),
      'lastTimestamp': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> _pickMedia({required bool isImage}) async {
    // 📸 ฟังก์ชันนี้ใช้เลือกภาพหรือวิดีโอจากคลังของเครื่อง
    // แล้วอัปโหลดไปยัง Firebase Storage ก่อนส่งข้อความ
    try {
      final picked = isImage
          ? await _picker.pickImage(
              source: ImageSource.gallery, imageQuality: 70)
          : await _picker.pickVideo(
              source: ImageSource.gallery,
              maxDuration: const Duration(minutes: 3),
            );

      if (picked == null) return;

      final file = File(picked.path);
      final url = await _uploadFile(file, isImage ? 'image' : 'video');
      await _sendMessage(mediaUrl: url, mediaType: isImage ? 'image' : 'video');
    } catch (e) {
      debugPrint('❌ pickMedia error: $e');
    }
  }

  Future<String> _uploadFile(File file, String type) async {
    // ☁️ ฟังก์ชันนี้ใช้สำหรับอัปโหลดไฟล์รูปภาพหรือวิดีโอไปยัง Firebase Storage
    // แล้วคืนค่า URL สำหรับนำไปแสดงใน Firestore
    final chatId =
        _getChatId(ref.read(authProvider).userModel!.uid, receiverId!);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}';
    final refStorage = FirebaseStorage.instance
        .ref()
        .child('chat_media/$chatId/$type/$fileName');

    final uploadTask = await refStorage.putFile(file);
    return await uploadTask.ref.getDownloadURL();
  }

  @override
  Widget build(BuildContext context) {
    // 🧱 ฟังก์ชันหลักในการสร้าง UI ของหน้าจอแชท
    // - ส่วนหัว (AppBar) แสดงชื่อผู้รับและรูปโปรไฟล์
    // - ส่วนกลางแสดงข้อความแชทแบบเรียลไทม์ (ผ่าน StreamBuilder)
    // - ส่วนล่างเป็นกล่องพิมพ์ข้อความและปุ่มแนบไฟล์
    final currentUser = ref.watch(authProvider).userModel;

    if (receiverId == null || receiverId!.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F3FF),
          title: const Text('แชท'),
        ),
        body: const Center(
          child: Text('❌ ไม่พบข้อมูลผู้รับ กรุณากดเข้าผ่านแจ้งเตือนอีกครั้ง'),
        ),
      );
    }

    final chatId = _getChatId(currentUser!.uid, receiverId!);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        // 🟣 ส่วนหัวของหน้าจอ — ดึงชื่อและรูปผู้รับแบบเรียลไทม์จาก Firestore
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 1,
        title: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(receiverId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || !snapshot.data!.exists) {
              return Row(
                children: const [
                  CircleAvatar(child: Icon(Icons.person)),
                  SizedBox(width: 8),
                  Text('ไม่ทราบชื่อ'),
                ],
              );
            }

            final userData = snapshot.data!.data() as Map<String, dynamic>;
            final receiverName = userData['username'] ?? 'ไม่ทราบชื่อ';
            final receiverPhoto = userData['photoUrl'] ?? '';

            return Row(
              children: [
                CircleAvatar(
                  backgroundImage: receiverPhoto.isNotEmpty
                      ? NetworkImage(receiverPhoto)
                      : null,
                  child: receiverPhoto.isEmpty
                      ? const Icon(Icons.person)
                      : null,
                ),
                const SizedBox(width: 8),
                Text(
                  receiverName,
                  style: const TextStyle(
                    color: Color(0xFF9B72CF),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            );
          },
        ),
      ),

      // 🩵 ส่วนเนื้อหาแชท — แสดงข้อความทั้งหมด
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F3FF), Color(0xFFE3D7F7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              // 📡 StreamBuilder ฟังการเปลี่ยนแปลงของข้อความแบบเรียลไทม์
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('chats')
                    .doc(chatId)
                    .collection('messages')
                    .orderBy('timestamp', descending: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  // 🕓 โหลดข้อมูล
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  // 📭 ถ้ายังไม่มีข้อความ
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('เริ่มต้นแชตกันได้เลย 💬'));
                  }

                  final messages = snapshot.data!.docs;

                  // 🧩 สร้างรายการข้อความแต่ละอันใน ListView
                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg =
                          messages[index].data() as Map<String, dynamic>;
                      final isMe = msg['senderId'] == currentUser.uid;
                      final text = msg['text'] ?? '';
                      final mediaUrl = msg['mediaUrl'] ?? '';
                      final mediaType = msg['mediaType'] ?? '';
                      final time = msg['timestamp'] != null
                          ? (msg['timestamp'] as Timestamp).toDate()
                          : DateTime.now();

                      // 🔹 ตรวจสอบประเภทข้อความ (ข้อความ, รูปภาพ, วิดีโอ)
                      Widget content;
                      if (mediaType == 'image' && mediaUrl.isNotEmpty) {
                        content = GestureDetector(
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) =>
                                Dialog(child: Image.network(mediaUrl)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(mediaUrl,
                                width: 200, fit: BoxFit.cover),
                          ),
                        );
                      } else if (mediaType == 'video' && mediaUrl.isNotEmpty) {
                        content = _VideoMessagePlayer(videoUrl: mediaUrl);
                      } else {
                        content = Text(
                          text,
                          style: const TextStyle(fontSize: 16),
                        );
                      }

                      // 💬 จัดตำแหน่งข้อความซ้าย/ขวา
                      return Align(
                        alignment: isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                              vertical: 4, horizontal: 8),
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 12),
                          decoration: BoxDecoration(
                            color: isMe
                                ? const Color(0xFFDCC8F7)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 3,
                                offset: const Offset(1, 2),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              content,
                              const SizedBox(height: 3),
                              Text(
                                '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // 🔤 ส่วนกล่องพิมพ์ข้อความด้านล่าง
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF0E9FF),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 3,
                    offset: const Offset(0, -1),
                  )
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon:
                        const Icon(Icons.photo, color: Color(0xFF9B72CF)),
                    onPressed: () => _pickMedia(isImage: true),
                  ),
                  IconButton(
                    icon:
                        const Icon(Icons.videocam, color: Color(0xFF9B72CF)),
                    onPressed: () => _pickMedia(isImage: false),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'พิมพ์ข้อความ...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Color(0xFF9B72CF)),
                    onPressed: () {
                      // 📤 เมื่อกดส่งข้อความ จะเรียก _sendMessage() แล้วล้างช่องพิมพ์
                      _sendMessage(text: _controller.text);
                      _controller.clear();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🎥 คลาสย่อยใช้สำหรับเล่นวิดีโอที่แนบในแชท
class _VideoMessagePlayer extends StatefulWidget {
  final String videoUrl;
  const _VideoMessagePlayer({required this.videoUrl});

  @override
  State<_VideoMessagePlayer> createState() => _VideoMessagePlayerState();
}

class _VideoMessagePlayerState extends State<_VideoMessagePlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;

  @override
  void initState() {
    // 🔹 เริ่มต้นตัวควบคุมวิดีโอเมื่อวิดเจ็ตถูกสร้าง
    // โหลดวิดีโอจาก URL แล้วตั้งค่าสถานะว่าโหลดสำเร็จ
    super.initState();
    _controller = VideoPlayerController.network(widget.videoUrl)
      ..initialize().then((_) {
        setState(() => _isInitialized = true);
      });
  }

  @override
  void dispose() {
    // 🧹 ล้างหน่วยความจำเมื่อวิดเจ็ตถูกทำลาย
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 🎬 แสดงวิดีโอในหน้าจอแชท พร้อมปุ่ม play/pause
    if (!_isInitialized) {
      return const SizedBox(
        width: 200,
        height: 150,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return GestureDetector(
      onTap: () {
        // ▶️ สลับสถานะระหว่างเล่น/หยุดเมื่อผู้ใช้แตะวิดีโอ
        setState(() {
          _controller.value.isPlaying
              ? _controller.pause()
              : _controller.play();
        });
      },
      child: AspectRatio(
        aspectRatio: _controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(_controller),
            if (!_controller.value.isPlaying)
              const Icon(Icons.play_circle_fill,
                  size: 50, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
