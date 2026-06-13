class ChatMessage {
  final String id;
  final String sender;
  final String message;
  final DateTime createdAt;
  final bool isTyping;
  final bool isError;

  const ChatMessage({
    required this.id,
    required this.sender,
    required this.message,
    required this.createdAt,
    this.isTyping = false,
    this.isError = false,
  });

  bool get isUser => sender == 'user';
  bool get isAI => sender == 'ai';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id']?.toString() ?? '',
      sender: json['sender'] as String? ?? 'user',
      message: json['message'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }
}
