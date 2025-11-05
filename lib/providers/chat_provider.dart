import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/chat_service.dart';

class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<MessageModel> _messages = [];

  List<MessageModel> get messages => _messages;

  void loadChat(String uid1, String uid2) {
    _chatService.streamMessages(uid1, uid2).listen((msgs) {
      _messages = msgs;
      notifyListeners();
    });
  }

  Future<void> sendMessage(MessageModel msg) async {
    await _chatService.sendMessage(msg);
  }
}
