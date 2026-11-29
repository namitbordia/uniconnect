class DemoProfile {
  const DemoProfile({
    required this.id,
    required this.name,
    required this.course,
    required this.academicYear,
    required this.bio,
    required this.skills,
    required this.interests,
  });

  final String id;
  final String name;
  final String course;
  final String academicYear;
  final String bio;
  final List<String> skills;
  final List<String> interests;

  String get courseLabel =>
      [course, academicYear].where((value) => value.isNotEmpty).join(' · ');

  factory DemoProfile.fromJson(Map<String, dynamic> json) {
    final id = json['_id'] as String? ?? json['id'] as String? ?? '';
    final name = json['name'] as String? ?? '';
    if (id.isEmpty || name.isEmpty) {
      throw const FormatException('The server returned an invalid profile.');
    }
    return DemoProfile(
      id: id,
      name: name,
      course: json['course'] as String? ?? '',
      academicYear: json['academicYear'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      skills: _stringList(json['skills']),
      interests: _stringList(json['interests']),
    );
  }

  static List<String> _stringList(Object? value) =>
      value is List ? value.whereType<String>().toList() : const [];
}
