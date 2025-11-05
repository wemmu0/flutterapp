import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/post_widget.dart';
import '../../models/post_model.dart';

class HashtagSearchScreen extends StatelessWidget {
  final String hashtag;

  const HashtagSearchScreen({super.key, required this.hashtag});

  @override
  Widget build(BuildContext context) {
    final lowerTag = hashtag.toLowerCase();

    final postsStream = FirebaseFirestore.instance
        .collection('posts')
        .where('hashtags', arrayContains: lowerTag)
        .orderBy('serverCreatedAt', descending: true)
        .snapshots();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: Text(
          '#$hashtag',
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
        child: StreamBuilder<QuerySnapshot>(
          stream: postsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF9B72CF)),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  '❌ เกิดข้อผิดพลาด: ${snapshot.error}',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  'ยังไม่มีโพสต์ในแฮชแท็กนี้ 📝',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              );
            }

            final posts = snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return PostModel.fromMap(data, doc.id);
            }).toList();

            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              itemCount: posts.length,
              separatorBuilder: (_, __) =>
                  const Divider(color: Color(0xFFD6C9F0), indent: 16, endIndent: 16),
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: PostWidget(post: posts[index]),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
