class CampusGroup {
  const CampusGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.memberCount,
    required this.creatorLabel,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final int memberCount;
  final String creatorLabel;

  factory CampusGroup.fromJson(Map<String, dynamic> json) {
    final id = json['_id'] as String? ?? json['id'] as String? ?? '';
    final members = json['memberUserIds'];
    if (id.isEmpty) {
      throw const FormatException('The server returned an invalid group.');
    }

    return CampusGroup(
      id: id,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      memberCount: members is List ? members.length : 0,
      creatorLabel:
          json['creatorLabel'] as String? ?? 'UniConnect Demo Student',
    );
  }
}

class GroupDraft {
  const GroupDraft({
    required this.name,
    required this.description,
    required this.category,
  });

  final String name;
  final String description;
  final String category;

  Map<String, Object?> toJson() => {
    'name': name,
    'description': description,
    'category': category,
  };
}
