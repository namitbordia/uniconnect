import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:uniconnect/core/network/api_client.dart';
import 'package:uniconnect/core/network/api_exception.dart';

void main() {
  test('network failures are exposed as actionable API exceptions', () async {
    final client = ApiClient(
      httpClient: MockClient(
        (_) async => throw http.ClientException('offline'),
      ),
      baseUrl: 'http://localhost:3000/api',
    );

    await expectLater(
      client.get('/groups'),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          'Could not connect to UniConnect. Check your network and API URL.',
        ),
      ),
    );
  });

  test('API service errors preserve server status and message', () async {
    final client = ApiClient(
      httpClient: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'message': 'Database is unavailable.'},
          }),
          503,
        ),
      ),
      baseUrl: 'http://localhost:3000/api',
    );

    await expectLater(
      client.get('/groups'),
      throwsA(
        isA<ApiException>()
            .having((error) => error.statusCode, 'statusCode', 503)
            .having(
              (error) => error.message,
              'message',
              'Database is unavailable.',
            ),
      ),
    );
  });
}
