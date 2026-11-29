import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uniconnect/core/config/prototype_ids.dart';
import 'package:uniconnect/core/network/api_client.dart';
import 'package:uniconnect/features/chat/services/chat_service.dart';
import 'package:uniconnect/features/profile/services/profile_service.dart';

void main() {
  test('profile reads and edits use the stable public demo user ID', () async {
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response(
        jsonEncode({
          'data': {
            'user': {
              '_id': PrototypeIds.demoUserId,
              'name': 'Alex Morgan',
              'course': 'Computer Science',
              'academicYear': 'Year 2',
              'bio': 'Prototype profile',
              'skills': ['Flutter'],
              'interests': [],
            },
          },
        }),
        200,
      );
    });
    final service = ProfileService(
      apiClient: ApiClient(
        httpClient: client,
        baseUrl: 'http://localhost:3000/api',
      ),
    );

    final profile = await service.getDemoProfile();
    final updated = await service.updateDemoProfile(
      name: 'Alex Morgan',
      course: 'Design',
      bio: 'Updated',
    );

    expect(profile.id, PrototypeIds.demoUserId);
    expect(updated.name, 'Alex Morgan');
    expect(requests.map((request) => request.url.path), [
      '/api/users/${PrototypeIds.demoUserId}',
      '/api/users/${PrototypeIds.demoUserId}',
    ]);
    expect(jsonDecode(requests.last.body), {
      'name': 'Alex Morgan',
      'course': 'Design',
      'bio': 'Updated',
    });
    for (final request in requests) {
      expect(request.headers.containsKey('authorization'), isFalse);
    }
  });

  test(
    'chat services load persisted conversations and send idempotency IDs',
    () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        if (request.url.path == '/api/conversations') {
          return http.Response(
            jsonEncode({
              'data': {
                'conversations': [
                  {
                    '_id': PrototypeIds.demoConversationId,
                    'title': 'Maya Patel',
                    'initials': 'MP',
                    'color': '#4F46E5',
                    'lastMessage': 'Saved message',
                    'lastMessageAt': '2026-10-29T12:00:00.000Z',
                  },
                ],
              },
            }),
            200,
          );
        }
        if (request.method == 'POST') {
          return http.Response(
            jsonEncode({
              'data': {
                'message': {
                  '_id': 'message-id',
                  'clientMessageId': 'client-id',
                  'senderUserId': PrototypeIds.demoUserId,
                  'senderName': 'Alex Morgan',
                  'isDemoUser': true,
                  'text': 'Saved message',
                  'createdAt': '2026-10-29T12:00:00.000Z',
                },
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'data': {
              'messages': [
                {
                  '_id': 'message-id',
                  'clientMessageId': 'client-id',
                  'senderUserId': PrototypeIds.demoUserId,
                  'senderName': 'Alex Morgan',
                  'isDemoUser': true,
                  'text': 'Saved message',
                  'createdAt': '2026-10-29T12:00:00.000Z',
                },
              ],
            },
          }),
          200,
        );
      });
      final service = ChatService(
        apiClient: ApiClient(
          httpClient: client,
          baseUrl: 'http://localhost:3000/api',
        ),
      );

      final conversations = await service.getConversations();
      final history = await service.getMessages(conversations.single.id);
      final sent = await service.sendMessage(
        conversations.single.id,
        text: 'Saved message',
        clientMessageId: 'client-id',
      );

      expect(conversations.single.title, 'Maya Patel');
      expect(history.single.text, 'Saved message');
      expect(service.isDemoUser(sent), isTrue);
      expect(jsonDecode(requests.last.body)['clientMessageId'], 'client-id');
      for (final request in requests) {
        expect(request.headers.containsKey('authorization'), isFalse);
      }
    },
  );
}
