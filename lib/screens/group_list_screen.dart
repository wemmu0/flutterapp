import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'group_detail_screen.dart';
import 'create_group_screen.dart';

class GroupListScreen extends StatelessWidget {
  const GroupListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final groupsRef = FirebaseFirestore.instance.collection('groups');

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F3FF),
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Color(0xFF9B72CF)),
        title: const Text(
          'กลุ่มทั้งหมด',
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
        child: Column(
          children: [
            // 🟣 ปุ่มสร้างกลุ่มใหม่
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateGroupScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    'สร้างกลุ่มใหม่',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9B72CF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 4,
                    shadowColor: Colors.black26,
                  ),
                ),
              ),
            ),

            const Divider(height: 1, color: Color(0xFFBDADEA)),

            // 📝 รายชื่อกลุ่มทั้งหมด
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: groupsRef.orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: Color(0xFF9B72CF)),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'ยังไม่มีกลุ่ม 😄',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    );
                  }

                  final groups = snapshot.data!.docs;

                  return ListView.separated(
                    itemCount: groups.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: Color(0xFFD6C9F0), indent: 20, endIndent: 20),
                    itemBuilder: (context, index) {
                      final data = groups[index].data() as Map<String, dynamic>;
                      final groupId = groups[index].id;
                      final groupName = data['name'] ?? 'Unnamed';
                      final photoUrl = data['photoUrl'] ?? '';

                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GroupDetailScreen(
                                groupId: groupId,
                                groupName: groupName,
                                groupPhoto: photoUrl,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            leading: CircleAvatar(
                              radius: 28,
                              backgroundImage:
                                  photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
                              backgroundColor: const Color(0xFFD9CFF3),
                              child: photoUrl.isEmpty
                                  ? const Icon(Icons.group, color: Color(0xFF9B72CF))
                                  : null,
                            ),
                            title: Text(
                              groupName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A306D),
                              ),
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios,
                                size: 18, color: Color(0xFF9B72CF)),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
