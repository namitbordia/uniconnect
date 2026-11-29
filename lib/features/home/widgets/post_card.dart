import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import 'comments_sheet.dart';

class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.postId,
    required this.name,
    required this.course,
    required this.time,
    required this.content,
    required this.initials,
    required this.color,
    required this.likes,
    this.tag,
  });

  final String postId;
  final String name;
  final String course;
  final String time;
  final String content;
  final String initials;
  final Color color;
  final int likes;
  final String? tag;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: widget.color.withValues(alpha: 0.14),
                  foregroundColor: widget.color,
                  child: Text(widget.initials),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${widget.course} · ${widget.time}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  tooltip: 'More options',
                  icon: const Icon(Icons.more_horiz),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (widget.tag != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  widget.tag!,
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(widget.content, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 14),
            const Divider(height: 1),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _liked = !_liked),
                  icon: Icon(
                    _liked ? Icons.favorite : Icons.favorite_border,
                    color: _liked ? Colors.redAccent : AppTheme.muted,
                    size: 19,
                  ),
                  label: Text(
                    '${widget.likes + (_liked ? 1 : 0)} likes',
                    style: TextStyle(
                      color: _liked ? Colors.redAccent : AppTheme.muted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _openComments,
                  icon: const Icon(
                    Icons.mode_comment_outlined,
                    color: AppTheme.muted,
                    size: 18,
                  ),
                  label: Text(
                    'Comment',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openComments() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => CommentsSheet(postId: widget.postId),
    );
  }
}
