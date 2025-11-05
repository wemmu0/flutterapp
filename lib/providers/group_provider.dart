import 'package:flutter/material.dart';
import '../models/group_model.dart';
import '../services/group_service.dart';

class GroupProvider with ChangeNotifier {
  final GroupService _groupService = GroupService();

  List<GroupModel> _groups = [];

  List<GroupModel> get groups => _groups;

  void fetchGroups() {
    _groupService.streamGroups().listen((list) {
      _groups = list;
      notifyListeners();
    });
  }

  Future<void> createGroup(GroupModel group) async {
    await _groupService.createGroup(group);
  }

  Future<void> joinGroup(String groupId, String userId) async {
    await _groupService.joinGroup(groupId, userId);
  }

  Future<void> leaveGroup(String groupId, String userId) async {
    await _groupService.leaveGroup(groupId, userId);
  }

  Future<void> deleteGroup(String groupId) async {
    await _groupService.deleteGroup(groupId);
  }

  Future<void> updateGroup(GroupModel group) async {
    await _groupService.updateGroup(group);
  }
}
