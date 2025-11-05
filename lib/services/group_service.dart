import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/group_model.dart';
import '../models/post_model.dart';

class GroupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<GroupModel>> streamGroups() {
    return _firestore.collection('groups')
        .snapshots()
        .map((snap) => snap.docs.map((doc) {
              return GroupModel.fromMap(doc.data());
            }).toList());
  }

  Future<void> createGroup(GroupModel group) async {
    await _firestore.collection('groups').doc(group.id).set(group.toMap());
  }

  Future<void> joinGroup(String groupId, String userId) async {
    await _firestore.collection('groups').doc(groupId).update({
      'members': FieldValue.arrayUnion([userId]),
    });
  }

  Future<void> leaveGroup(String groupId, String userId) async {
    await _firestore.collection('groups').doc(groupId).update({
      'members': FieldValue.arrayRemove([userId]),
    });
  }

  Future<void> deleteGroup(String groupId) async {
    await _firestore.collection('groups').doc(groupId).delete();
  }

  Future<void> updateGroup(GroupModel group) async {
    await _firestore.collection('groups').doc(group.id).update(group.toMap());
  }

  // ดึงโพสต์ในกลุ่ม
  Stream<List<PostModel>> streamPostsInGroup(String groupId) {
    return _firestore
        .collection('groups')
        .doc(groupId)
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) =>
                PostModel.fromMap(doc.data()))
            .toList());
  }
}
