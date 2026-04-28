enum MessageType { user, krishna }

class Message {
  final String text;
  final MessageType type;
  final DateTime timestamp;
  bool isPlaying;

  Message({
    required this.text,
    required this.type,
    DateTime? timestamp,
    this.isPlaying = false,
  }) : timestamp = timestamp ?? DateTime.now();

  bool get isUser => type == MessageType.user;
  bool get isKrishna => type == MessageType.krishna;
}
