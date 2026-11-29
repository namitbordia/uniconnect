class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.clientMessageId,
    required this.senderUserId,
    required this.senderName,
    required this.isDemoUser,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String clientMessageId;
  final String senderUserId;
  final String senderName;
  final bool isDemoUser;
  final String text;
  final DateTime createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final id = json['_id'] as String? ?? json['id'] as String? ?? '';
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    if (id.isEmpty || createdAt == null) {
      throw const FormatException('The server returned an invalid message.');
    }
    return ChatMessage(
      id: id,
      clientMessageId: json['clientMessageId'] as String? ?? id,
      senderUserId: json['senderUserId']?.toString() ?? '',
      senderName: json['senderName'] as String? ?? 'Campus member',
      isDemoUser: json['isDemoUser'] as bool? ?? false,
      text: json['text'] as String? ?? '',
      createdAt: createdAt,
    );
  }
}
