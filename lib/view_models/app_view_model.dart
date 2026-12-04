import 'package:flutter/foundation.dart';

import '../models/sorta_models.dart';

class AppViewModel extends ChangeNotifier {
  String? _name;
  String? _email;
  AccountType _accountType = AccountType.member;
  int _tokens = 0;
  final List<ScanLog> _scans = [];
  final List<WastePost> _posts = [
    WastePost(
      name: 'Amina W.',
      material: 'PET',
      count: 8,
      location: 'Kilimani, Nairobi',
      owner: 'Amina',
    ),
    WastePost(
      name: 'Brian K.',
      material: 'HDPE',
      count: 5,
      location: 'Lavington, Nairobi',
      owner: 'Brian',
    ),
    WastePost(
      name: 'Njeri M.',
      material: 'PP',
      count: 12,
      location: 'Kileleshwa, Nairobi',
      owner: 'Njeri',
    ),
  ];
  final List<ChatThread> _chats = [
    ChatThread(
      'GreenLoop Recycling',
      'Thanks for sorting those bottles! We can collect tomorrow.',
      '10:42',
      1,
    ),
    ChatThread(
      'Amina W.',
      'Are you still looking for clean PET bottles?',
      'Yesterday',
      0,
    ),
  ];

  bool get isAuthenticated => _name != null;
  String get name => _name ?? '';
  String get email => _email ?? '';
  AccountType get accountType => _accountType;
  int get tokens => _tokens;
  List<ScanLog> get scans => List.unmodifiable(_scans);
  List<WastePost> get posts => List.unmodifiable(_posts);
  List<ChatThread> get chats => List.unmodifiable(_chats);

  void signIn(String name, String email, AccountType type) {
    _name = name;
    _email = email;
    _accountType = type;
    notifyListeners();
  }

  void signOut() {
    _name = null;
    _email = null;
    notifyListeners();
  }

  void addConfirmedScan(ScanResult result) {
    _tokens++;
    final timestamp = DateTime.now();
    for (final detection in result.detections) {
      _scans.insert(
        0,
        ScanLog(
          detection.object,
          detection.material,
          timestamp,
          count: detection.count,
        ),
      );
    }
    notifyListeners();
  }

  void addWastePost(WastePost post) {
    _posts.insert(0, post);
    notifyListeners();
  }

  void verifyWastePost(WastePost post) {
    post.status = 'Verified';
    notifyListeners();
  }

  ChatThread openChat(String title) {
    final index = _chats.indexWhere((chat) => chat.name == title);
    if (index >= 0) return _chats[index];

    final chat = ChatThread(
      title,
      'Start a conversation about a collection.',
      'Now',
      0,
    );
    _chats.insert(0, chat);
    notifyListeners();
    return chat;
  }

  void sendMessage(ChatThread chat, String message) {
    chat.lastMessage = message;
    chat.time = 'Now';
    notifyListeners();
  }
}
