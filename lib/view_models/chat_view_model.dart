import 'package:flutter/foundation.dart';

import '../models/sorta_models.dart';

class ChatViewModel extends ChangeNotifier {
  ChatViewModel({required this.chat, required this.onSendMessage})
    : initialMessage = chat.lastMessage;

  final ChatThread chat;
  final void Function(ChatThread, String) onSendMessage;
  final String initialMessage;
  final List<String> _messages = [];

  List<String> get messages => List.unmodifiable(_messages);

  void send(String message) {
    final text = message.trim();
    if (text.isEmpty) return;
    _messages.add(text);
    onSendMessage(chat, text);
    notifyListeners();
  }
}
