import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/user_model.dart';
import '../screens/hashtag_search_screen.dart';
import 'other_profile_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String query = '';
  bool isLoading = false;
  List<UserModel> searchResults = [];
  List<String> hashtagResults = [];

  Future<void> _searchUsers(String input) async {
    final searchText = input.trim().toLowerCase();
    setState(() {
      query = searchText;
      isLoading = true;
      hashtagResults = [];
      searchResults = [];
    });

    try {
      if (searchText.isEmpty) return;

      if (searchText.startsWith('#')) {
        final tag = searchText.substring(1);
        final snapshot = await FirebaseFirestore.instance
            .collection('hashtags')
            .where('name', isGreaterThanOrEqualTo: tag)
            .where('name', isLessThanOrEqualTo: '$tag\uf8ff')
            .orderBy('name')
            .get();

        setState(() {
          hashtagResults = snapshot.docs.map((doc) => doc.id.toString()).toList();
        });
      } else {
        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .where('username_lowercase', isGreaterThanOrEqualTo: searchText)
            .where('username_lowercase', isLessThanOrEqualTo: '$searchText\uf8ff')
            .get();

        setState(() {
          searchResults =
              snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
        });
      }
    } catch (e) {
      debugPrint('❌ Search error: $e');
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: const Color(0xFFF5F3FF),
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: const Text(
          'ค้นหา',
          style: TextStyle(
            color: Color(0xFF9B72CF),
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: _searchUsers,
              decoration: InputDecoration(
                hintText: '🔍 พิมพ์ชื่อผู้ใช้ หรือ #แฮชแท็ก...',
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search, color: Color(0xFF9B72CF)),
                hintStyle: const TextStyle(color: Colors.grey),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFF9B72CF)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  borderSide: BorderSide(color: Color(0xFF9B72CF), width: 1.5),
                ),
              ),
            ),
          ),
        ),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF9B72CF)),
            )
          : query.isEmpty
              ? const Center(
                  child: Text(
                    '🔎 พิมพ์ชื่อหรือ #แฮชแท็ก เพื่อค้นหา',
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                )
              : hashtagResults.isNotEmpty
                  ? _buildHashtagResults()
                  : searchResults.isEmpty
                      ? const Center(
                          child: Text(
                            'ไม่พบผลลัพธ์ 😢',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        )
                      : _buildUserResults(),
    );
  }

  Widget _buildHashtagResults() {
    return ListView.builder(
      itemCount: hashtagResults.length,
      itemBuilder: (context, index) {
        final tag = hashtagResults[index];
        return ListTile(
          leading: const Icon(Icons.tag, color: Color(0xFF9B72CF)),
          title: Text(
            '#$tag',
            style: const TextStyle(
              color: Color(0xFF4A306D),
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: const Text(
            'แตะเพื่อดูโพสต์ทั้งหมดในแท็กนี้',
            style: TextStyle(color: Colors.grey),
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => HashtagSearchScreen(hashtag: tag)),
            );
          },
        );
      },
    );
  }

  Widget _buildUserResults() {
    return ListView.builder(
      itemCount: searchResults.length,
      itemBuilder: (context, index) {
        final user = searchResults[index];
        return StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const ListTile(
                leading: CircleAvatar(child: Icon(Icons.person)),
                title: Text('Loading...'),
              );
            }

            final data = snapshot.data!.data() as Map<String, dynamic>?;
            final photoUrl = data?['photoUrl'] ?? user.photoUrl;
            final username = data?['username'] ?? user.username;
            final email = data?['email'] ?? user.email;

            return ListTile(
              leading: CircleAvatar(
                backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                    ? NetworkImage(photoUrl)
                    : null,
                backgroundColor: const Color(0xFFD9CFF3),
                child: (photoUrl == null || photoUrl.isEmpty)
                    ? const Icon(Icons.person, color: Color(0xFF9B72CF))
                    : null,
              ),
              title: Text(
                username,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4A306D),
                ),
              ),
              subtitle: Text(
                email,
                style: const TextStyle(color: Colors.grey),
              ),
              trailing:
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => OtherProfileScreen(user: user)),
                );
              },
            );
          },
        );
      },
    );
  }
}
