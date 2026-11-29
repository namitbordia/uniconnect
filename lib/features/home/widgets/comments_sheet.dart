import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/network/api_exception.dart';
import '../models/post_comment.dart';
import '../services/comments_service.dart';

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({super.key, required this.postId, this.service});

  final String postId;
  final CommentsService? service;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  late final CommentsService _service = widget.service ?? CommentsService();
  final _controller = TextEditingController();
  final List<PostComment> _comments = [];
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _validationMessage;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadComments({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }
    try {
      final comments = await _service.getComments(widget.postId);
      if (!mounted) return;
      setState(() {
        _comments
          ..clear()
          ..addAll(comments);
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

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() => _validationMessage = 'Write a comment first.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _validationMessage = null;
      _errorMessage = null;
    });

    try {
      final comment = await _service.createComment(widget.postId, text);
      if (!mounted) return;
      setState(() {
        _comments.add(comment);
        _controller.clear();
        _isSubmitting = false;
      });
      await _loadComments(showLoading: false);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = _errorText(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          12 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Comments',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Close comments',
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (_errorMessage != null)
                Material(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(12),
                  child: ListTile(
                    dense: true,
                    title: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Color(0xFFB91C1C)),
                    ),
                    trailing: IconButton(
                      onPressed: _isLoading ? null : _loadComments,
                      tooltip: 'Retry',
                      icon: const Icon(Icons.refresh),
                    ),
                  ),
                ),
              Expanded(child: _buildCommentList(context)),
              TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 3,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  hintText: 'Write a comment...',
                  counterText: '',
                  errorText: _validationMessage,
                  suffixIcon: IconButton(
                    onPressed: _isSubmitting ? null : _submit,
                    tooltip: 'Send comment',
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.send_rounded,
                            color: AppTheme.primary,
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentList(BuildContext context) {
    if (_isLoading && _comments.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null && _comments.isEmpty) {
      return const Center(child: Text('Comments could not be loaded.'));
    }
    if (_comments.isEmpty) {
      return const Center(
        child: Text('No comments yet. Start the conversation.'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: _comments.length,
      separatorBuilder: (context, index) => const Divider(height: 20),
      itemBuilder: (context, index) {
        final comment = _comments[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              comment.authorName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(comment.text),
            const SizedBox(height: 4),
            Text(
              _formatTime(comment.createdAt),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }

  String _errorText(Object error) => error is ApiException
      ? error.message
      : 'Something went wrong. Please try again.';

  String _formatTime(DateTime time) {
    final local = time.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}
