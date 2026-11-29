import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../widgets/event_card.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  static const _events = [
    _EventData(
      'Design & Build Night',
      '12 JUN',
      '5:30 PM',
      'Innovation Hub',
      'Campus Creators',
      AppTheme.primary,
    ),
    _EventData(
      'Summer Internship Panel',
      '15 JUN',
      '2:00 PM',
      'Lecture Hall B',
      'Career Society',
      AppTheme.secondary,
    ),
    _EventData(
      'Campus Green Day',
      '21 JUN',
      '10:00 AM',
      'South Quad',
      'Eco Students',
      Color(0xFF16A34A),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateEvent(context),
        icon: const Icon(Icons.add),
        label: const Text('Create event'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
          children: [
            Text(
              'Make plans, meet people, and try something new.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Text(
              'Upcoming events',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ..._events.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: EventCard(
                  title: event.title,
                  date: event.date,
                  time: event.time,
                  location: event.location,
                  organizer: event.organizer,
                  color: event.color,
                  onDetails: () => _showEventDetails(context, event),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _showEventDetails(BuildContext context, _EventData event) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(event.title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Text('${event.date} · ${event.time}'),
            const SizedBox(height: 6),
            Text(event.location),
            const SizedBox(height: 6),
            Text('Organized by ${event.organizer}'),
            const SizedBox(height: 16),
            const Text(
              'Join fellow students for an afternoon of ideas, conversation, and community.',
            ),
          ],
        ),
      ),
    );
  }

  static void _showCreateEvent(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create an event'),
        content: const Text(
          'Event publishing will be available when the UniConnect backend is connected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class _EventData {
  const _EventData(
    this.title,
    this.date,
    this.time,
    this.location,
    this.organizer,
    this.color,
  );

  final String title;
  final String date;
  final String time;
  final String location;
  final String organizer;
  final Color color;
}
