import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

class EventCard extends StatefulWidget {
  const EventCard({
    super.key,
    required this.title,
    required this.date,
    required this.time,
    required this.location,
    required this.organizer,
    required this.color,
    required this.onDetails,
  });

  final String title;
  final String date;
  final String time;
  final String location;
  final String organizer;
  final Color color;
  final VoidCallback onDetails;

  @override
  State<EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<EventCard> {
  bool _registered = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 58,
                  height: 64,
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.date.split(' ').first,
                        style: TextStyle(
                          color: widget.color,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        widget.date.split(' ').last,
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${widget.time} · ${widget.location}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Hosted by ${widget.organizer}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: widget.onDetails,
                  tooltip: 'Event details',
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: _registered
                  ? OutlinedButton.icon(
                      onPressed: () => setState(() => _registered = false),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Registered · Cancel'),
                    )
                  : FilledButton(
                      onPressed: () => setState(() => _registered = true),
                      child: const Text('Register'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
