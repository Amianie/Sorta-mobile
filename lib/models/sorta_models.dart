enum AccountType { member, recycler }

class WastePost {
  WastePost({
    required this.name,
    required this.material,
    required this.count,
    required this.location,
    required this.owner,
    this.status = 'Available',
  });

  final String name;
  final String material;
  final int count;
  final String location;
  final String owner;
  String status;
}

class ScanLog {
  ScanLog(this.object, this.material, this.time, {this.count = 1});

  final String object;
  final String material;
  final DateTime time;
  final int count;
}

class PlasticDetection {
  const PlasticDetection({
    required this.object,
    required this.material,
    required this.count,
    required this.confidence,
  });

  final String object;
  final String material;
  final int count;
  final double confidence;
}

class ScanResult {
  const ScanResult(this.detections);

  final List<PlasticDetection> detections;
}

class ChatThread {
  ChatThread(this.name, this.lastMessage, this.time, this.unread);

  final String name;
  String lastMessage;
  String time;
  int unread;
}
