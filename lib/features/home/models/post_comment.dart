class PostComment {
  const PostComment({
    required this.id,
    required this.postId,
    required this.text,
    required this.authorName,
    required this.createdAt,
  });

  final String id;
  final String postId;
  final String text;
  final String authorName;
  final DateTime createdAt;

  factory PostComment.fromJson(Map<String, dynamic> json) {
    final id = json['_id'] as String? ?? json['id'] as String? ?? '';
    final post = json['postId'];
    final postId = post is Map<String, dynamic>
        ? post['_id'] as String? ?? ''
        : post?.toString() ?? '';
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    if (id.isEmpty || postId.isEmpty || createdAt == null) {
      throw const FormatException('The server returned an invalid comment.');
    }

    return PostComment(
      id: id,
      postId: postId,
      text: json['text'] as String? ?? '',
      authorName: json['authorName'] as String? ?? 'Campus member',
      createdAt: createdAt,
    );
  }
}
