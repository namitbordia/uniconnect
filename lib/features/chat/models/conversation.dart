class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.initials,
    required this.color,
    required this.lastMessage,
    required this.lastMessageAt,
  });

  final String id;
  final String title;
  final String initials;
  final String color;
  final String lastMessage;
  final DateTime lastMessageAt;

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final id = json['_id'] as String? ?? json['id'] as String? ?? '';
    final lastMessageAt = DateTime.tryParse(
      json['lastMessageAt'] as String? ?? '',
    );
    if (id.isEmpty || lastMessageAt == null) {
      throw const FormatException(
        'The server returned an invalid conversation.',
      );
    }
    return Conversation(
      id: id,
      title: json['title'] as String? ?? 'Conversation',
      initials: json['initials'] as String? ?? 'UC',
      color: json['color'] as String? ?? '#4F46E5',
      lastMessage: json['lastMessage'] as String? ?? '',
      lastMessageAt: lastMessageAt,
    );
  }
}
