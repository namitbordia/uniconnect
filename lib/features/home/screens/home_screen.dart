import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../widgets/home_header.dart';
import '../widgets/post_card.dart';
import '../widgets/quick_action_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedFilter = 'For you';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            HomeHeader(
              onNotifications: () => _showMessage('You are all caught up!'),
            ),
            const SizedBox(height: 24),
            Text(
              'Good Afternoon, namit bordia',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 5),
            Text(
              'My campus community is waiting.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            TextField(
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search people, groups, or events',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 24),
            _sectionTitle(context, 'Quick actions'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: QuickActionCard(
                    title: 'Find a group',
                    subtitle: 'Build together',
                    icon: Icons.groups_rounded,
                    color: AppTheme.primary,
                    onTap: () => context.go('/groups'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: QuickActionCard(
                    title: 'Explore events',
                    subtitle: 'See what is on',
                    icon: Icons.event_rounded,
                    color: AppTheme.secondary,
                    onTap: () => context.go('/events'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            _sectionTitle(context, 'Campus feed'),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['For you', 'Following', 'Projects', 'Study tips']
                    .map(
                      (filter) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (_) =>
                              setState(() => _selectedFilter = filter),
                          selectedColor: const Color(0xFFE0E7FF),
                          labelStyle: TextStyle(
                            color: _selectedFilter == filter
                                ? AppTheme.primary
                                : AppTheme.muted,
                            fontWeight: FontWeight.w600,
                          ),
                          side: BorderSide.none,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            if (_selectedFilter != 'Study tips') ...[
              const SizedBox(height: 12),
              const PostCard(
                postId: '65f100000000000000000001',
                name: 'namit bordia',
                course: 'Computer Science',
                time: '2h ago',
                initials: 'nb',
                color: AppTheme.primary,
                likes: 24,
                tag: 'Project',
                content:
                    'Our team just shipped the first prototype of a campus navigation app! Looking for one more designer to join us. 🚀',
              ),
            ],
            if (_selectedFilter != 'Projects') ...[
              const SizedBox(height: 12),
              const PostCard(
                postId: '65f100000000000000000002',
                name: 'naman bordia',
                course: 'cse · Year 2',
                time: '4h ago',
                initials: 'nb',
                color: AppTheme.secondary,
                likes: 18,
                tag: 'Study tips',
                content:
                    'Starting a small study group for genetics this Thursday. We will meet at the library cafe — everyone is welcome!',
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}
