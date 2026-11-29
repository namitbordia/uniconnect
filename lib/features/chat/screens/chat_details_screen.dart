import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/network/api_exception.dart';
import '../models/chat_message.dart';
import '../services/chat_service.dart';
import '../widgets/message_bubble.dart';
import '../widgets/message_input.dart';

class ChatDetailsScreen extends StatefulWidget {
  const ChatDetailsScreen({super.key, required this.chatId, this.service});

  final String chatId;
  final ChatService? service;

  @override
  State<ChatDetailsScreen> createState() => _ChatDetailsScreenState();
}

class _ChatDetailsScreenState extends State<ChatDetailsScreen> {
  late final ChatService _service = widget.service ?? ChatService();
  final List<ChatMessage> _messages = [];
  final Map<String, String> _pendingClientIds = {};
  bool _isLoading = true;
  bool _isSending = false;
  String? _errorMessage;
  String _name = 'Maya Patel';

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final conversations = await _service.getConversations();
      final matches = conversations
          .where((item) => item.id == widget.chatId)
          .toList();
      final conversation = matches.isEmpty ? null : matches.first;
      if (conversation == null) {
        throw const ApiException('Conversation not found.');
      }
      final messages = await _service.getMessages(widget.chatId);
      if (!mounted) return;
      setState(() {
        _name = conversation.title;
        _messages
          ..clear()
          ..addAll(messages);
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

  Future<bool> _send(String text) async {
    if (_isSending) return false;
    setState(() {
      _isSending = true;
      _errorMessage = null;
    });
    try {
      final clientMessageId = _pendingClientIds.putIfAbsent(
        text,
        _service.createClientMessageId,
      );
      final message = await _service.sendMessage(
        widget.chatId,
        text: text,
        clientMessageId: clientMessageId,
      );
      if (!mounted) return false;
      setState(() {
        final index = _messages.indexWhere(
          (existing) => existing.clientMessageId == message.clientMessageId,
        );
        if (index == -1) {
          _messages.add(message);
        } else {
          _messages[index] = message;
        }
        _pendingClientIds.remove(text);
        _messages.sort(
          (left, right) => left.createdAt.compareTo(right.createdAt),
        );
      });
      return true;
    } catch (error) {
      if (!mounted) return false;
      setState(() => _errorMessage = _errorText(error));
      return false;
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFE0E7FF),
              child: Icon(Icons.person, color: AppTheme.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_name, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  'UniConnect prototype chat',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.muted,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (_errorMessage != null)
              Material(
                color: const Color(0xFFFEF2F2),
                child: ListTile(
                  dense: true,
                  title: Text(_errorMessage!),
                  trailing: IconButton(
                    tooltip: 'Retry',
                    onPressed: _isLoading ? null : _loadMessages,
                    icon: const Icon(Icons.refresh),
                  ),
                ),
              ),
            Expanded(child: _messageList()),
            MessageInput(
              enabled: !_isLoading && !_isSending && _errorMessage == null,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageList() {
    if (_isLoading && _messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null && _messages.isEmpty) {
      return const Center(child: Text('Messages could not be loaded.'));
    }
    if (_messages.isEmpty) {
      return const Center(child: Text('No messages yet. Say hello!'));
    }
    return ListView(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      children: _messages.reversed
          .map(
            (message) => MessageBubble(
              text: message.text,
              time: _formatTime(message.createdAt),
              isMine: message.isDemoUser,
            ),
          )
          .toList(),
    );
  }

  String _formatTime(DateTime time) {
    final local = time.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _errorText(Object error) => error is ApiException
      ? error.message
      : 'Something went wrong. Please try again.';
}
