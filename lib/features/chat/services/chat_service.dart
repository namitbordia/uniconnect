import '../../../core/config/prototype_ids.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';

class ChatService {
  ChatService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<Conversation>> getConversations() async {
    final response = await _apiClient.get('/conversations');
    final data = response['data'];
    final conversations = data is Map<String, dynamic>
        ? data['conversations']
        : null;
    if (conversations is! List) {
      throw const ApiException(
        'The server returned an invalid conversations list.',
      );
    }
    try {
      return conversations
          .whereType<Map<String, dynamic>>()
          .map(Conversation.fromJson)
          .toList();
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<List<ChatMessage>> getMessages(String conversationId) async {
    final response = await _apiClient.get(
      '/conversations/${Uri.encodeComponent(conversationId)}/messages',
    );
    final data = response['data'];
    final messages = data is Map<String, dynamic> ? data['messages'] : null;
    if (messages is! List) {
      throw const ApiException('The server returned an invalid message list.');
    }
    try {
      return messages
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList();
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<ChatMessage> sendMessage(
    String conversationId, {
    required String text,
    required String clientMessageId,
  }) async {
    final response = await _apiClient.post(
      '/conversations/${Uri.encodeComponent(conversationId)}/messages',
      body: {'text': text, 'clientMessageId': clientMessageId},
    );
    final data = response['data'];
    final message = data is Map<String, dynamic> ? data['message'] : null;
    if (message is! Map<String, dynamic>) {
      throw const ApiException('The server returned an invalid message.');
    }
    try {
      return ChatMessage.fromJson(message);
    } on FormatException catch (error) {
      throw ApiException(error.message);
    }
  }

  String createClientMessageId() =>
      'demo-${DateTime.now().microsecondsSinceEpoch}';

  bool isDemoUser(ChatMessage message) =>
      message.senderUserId == PrototypeIds.demoUserId;
}
