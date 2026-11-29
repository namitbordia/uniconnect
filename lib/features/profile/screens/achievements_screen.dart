import 'package:flutter/material.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  static const _achievements = [
    _Achievement(
      'Early Connector',
      'Joined the UniConnect community',
      Icons.waving_hand_rounded,
      Color(0xFF4F46E5),
    ),
    _Achievement(
      'Team Player',
      'Contributed to your first group',
      Icons.groups_rounded,
      Color(0xFF7C3AED),
    ),
    _Achievement(
      'Campus Explorer',
      'Registered for a campus event',
      Icons.explore_rounded,
      Color(0xFF0F766E),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Your milestones',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'A little progress worth celebrating.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            ..._achievements.map(
              (achievement) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: achievement.color.withValues(
                        alpha: 0.12,
                      ),
                      child: Icon(achievement.icon, color: achievement.color),
                    ),
                    title: Text(achievement.title),
                    subtitle: Text(achievement.description),
                    trailing: const Icon(
                      Icons.check_circle,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline, color: Color(0xFF64748B)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'More achievements unlock as you explore the community.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Achievement {
  const _Achievement(this.title, this.description, this.icon, this.color);

  final String title;
  final String description;
  final IconData icon;
  final Color color;
}
