import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/network/api_exception.dart';
import '../models/campus_group.dart';
import '../services/groups_service.dart';
import '../widgets/create_group_dialog.dart';
import '../widgets/group_card.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key, this.service});

  final GroupsService? service;

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  late final GroupsService _service = widget.service ?? GroupsService();
  final List<CampusGroup> _groups = [];
  String _filter = 'All';
  String _query = '';
  String? _errorMessage;
  bool _isLoading = true;
  bool _isCreating = false;
  String? _openingGroupId;

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final groups = await _service.getGroups();
      if (!mounted) return;
      setState(() {
        _groups
          ..clear()
          ..addAll(groups);
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _errorText(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final visibleGroups = _groups.where((group) {
      final matchesFilter = _filter == 'All' || group.category == _filter;
      final query = _query.toLowerCase();
      final matchesQuery =
          group.name.toLowerCase().contains(query) ||
          group.description.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Groups')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isCreating ? null : _createGroup,
        icon: _isCreating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add),
        label: Text(_isCreating ? 'Creating...' : 'Create group'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          children: [
            Text(
              'Find your people and make something great.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search groups',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: ['All', 'Project', 'Study']
                  .map(
                    (filter) => ChoiceChip(
                      label: Text(filter),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                      selectedColor: const Color(0xFFE0E7FF),
                      side: BorderSide.none,
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
            if (_isLoading && _groups.isEmpty)
              const Padding(
                padding: EdgeInsets.all(36),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_errorMessage != null && _groups.isEmpty)
              _loadErrorView()
            else ...[
              if (_errorMessage != null) _loadErrorView(),
              if (visibleGroups.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: Text('No groups match this filter.')),
                )
              else
                ...visibleGroups.map(
                  (group) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GroupCard(
                      name: group.name,
                      description: group.description,
                      category: group.category,
                      members: group.memberCount,
                      icon: group.category == 'Study'
                          ? Icons.auto_stories_rounded
                          : Icons.groups_rounded,
                      color: group.category == 'Study'
                          ? AppTheme.secondary
                          : AppTheme.primary,
                      onTap: () => _openGroup(group),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _loadErrorView() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(_errorMessage ?? 'Groups could not be loaded.'),
            ),
            IconButton(
              onPressed: _isLoading ? null : _loadGroups,
              tooltip: 'Retry',
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _createGroup() async {
    final draft = await showDialog<GroupDraft>(
      context: context,
      builder: (context) => const CreateGroupDialog(),
    );
    if (draft == null || !mounted || _isCreating) return;

    setState(() {
      _isCreating = true;
      _errorMessage = null;
    });
    try {
      final group = await _service.createGroup(draft);
      if (!mounted) return;
      setState(() {
        _groups.insert(0, group);
        _isCreating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Group created and saved.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadGroups(showLoading: false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isCreating = false;
        _errorMessage = _errorText(error);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not create group: ${_errorText(error)}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _openGroup(CampusGroup group) async {
    if (_openingGroupId != null) return;
    setState(() => _openingGroupId = group.id);
    try {
      final details = await _service.getGroup(group.id);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(details.name, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(details.description),
              const SizedBox(height: 8),
              Text(
                '${details.memberCount} members · ${details.category} group',
              ),
              const SizedBox(height: 6),
              Text(
                'Created by ${details.creatorLabel}. The demo student is included as a group member.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not load group: ${_errorText(error)}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _openingGroupId = null);
    }
  }

  String _errorText(Object error) => error is ApiException
      ? error.message
      : 'Something went wrong. Please try again.';
}
