import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/network/api_exception.dart';
import '../models/demo_profile.dart';
import '../services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.service});

  final ProfileService? service;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileService _service = widget.service ?? ProfileService();
  DemoProfile? _profile;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final profile = await _service.getDemoProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _errorText(error);
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: _showSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: _isLoading && _profile == null
            ? const Center(child: CircularProgressIndicator())
            : _profile == null
            ? _loadErrorView()
            : _profileContent(_profile!),
      ),
    );
  }

  Widget _profileContent(DemoProfile profile) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        if (_errorMessage != null) _inlineError(),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: const Color(0xFFE0E7FF),
                  child: Text(
                    _initials(profile.name),
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profile.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  profile.courseLabel,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Text(profile.bio, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : () => _editProfile(profile),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(_isSaving ? 'Saving...' : 'Edit profile'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _sectionTitle('Skills'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: profile.skills
              .map(
                (skill) => Chip(
                  label: Text(skill),
                  backgroundColor: Colors.white,
                  side: BorderSide.none,
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 22),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFEF3C7),
              child: Icon(
                Icons.emoji_events_outlined,
                color: Color(0xFFD97706),
              ),
            ),
            title: const Text('Achievements'),
            subtitle: const Text('Your milestones and badges'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/profile/achievements'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFF1F5F9),
              child: Icon(Icons.settings_outlined, color: AppTheme.muted),
            ),
            title: const Text('Settings'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showSettings,
          ),
        ),
      ],
    );
  }

  Widget _loadErrorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _errorMessage ?? 'Profile could not be loaded.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isLoading ? null : _loadProfile,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    ),
  );

  Widget _inlineError() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: const Color(0xFFFEF2F2),
      borderRadius: BorderRadius.circular(14),
      child: ListTile(
        title: Text(_errorMessage!),
        trailing: IconButton(
          tooltip: 'Retry',
          onPressed: _isLoading ? null : _loadProfile,
          icon: const Icon(Icons.refresh),
        ),
      ),
    ),
  );

  Widget _sectionTitle(String title) =>
      Text(title, style: Theme.of(context).textTheme.titleLarge);

  Future<void> _editProfile(DemoProfile profile) async {
    final result = await context.push<Map<String, String>>(
      '/profile/edit',
      extra: {
        'name': profile.name,
        'course': profile.course,
        'bio': profile.bio,
      },
    );
    if (result == null || !mounted || _isSaving) return;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      final updated = await _service.updateDemoProfile(
        name: result['name'] ?? profile.name,
        course: result['course'] ?? profile.course,
        bio: result['bio'] ?? profile.bio,
      );
      if (!mounted) return;
      setState(() {
        _profile = updated;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = _errorText(error);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save your profile: ${_errorText(error)}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSettings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              leading: Icon(Icons.notifications_outlined),
              title: Text('Notifications'),
              subtitle: Text('Notification preferences prototype'),
            ),
            const ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('Privacy'),
              subtitle: Text('Privacy preferences prototype'),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts
        .take(2)
        .map((part) => part.substring(0, 1))
        .join()
        .toUpperCase();
  }

  String _errorText(Object error) => error is ApiException
      ? error.message
      : 'Something went wrong. Please try again.';
}
