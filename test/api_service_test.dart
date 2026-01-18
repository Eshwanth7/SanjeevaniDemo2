import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sanjeevani/api/api_service.dart';

void main() {
  test('sendBloodRequest returns true on 201 and sends expected payload', () async {
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/blood-request');
      expect(request.headers['content-type']?.contains('application/json'), isTrue);
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['name'], 'Alice');
      expect(body['bloodGroup'], 'A+');
      expect(body['units'], 2);

      final response = {'message': 'ok', 'data': {'id': '123'}};
      return http.Response(jsonEncode(response), 201);
    });

    final result = await ApiService.sendBloodRequest(
      name: 'Alice',
      bloodType: 'A+',
      units: 2,
      contact: '123',
      purpose: 'Donation',
      client: mockClient,
    );

    expect(result, isTrue);
  });

  test('sendBloodRequest retries on failure and succeeds when a later attempt returns 201', () async {
    int calls = 0;
    final mockClient = MockClient((request) async {
      calls++;
      if (calls == 1) return http.Response('error', 500);
      final response = {'message': 'ok', 'data': {'id': 'abc'}};
      return http.Response(jsonEncode(response), 201);
    });

    final result = await ApiService.sendBloodRequest(
      name: 'Bob',
      bloodType: 'B-',
      units: 1,
      contact: '456',
      purpose: 'Test',
      client: mockClient,
    );

    expect(result, isTrue);
    expect(calls, greaterThanOrEqualTo(2));
  });

  test('sendBloodRequest returns false after exhausting retries', () async {
    final mockClient = MockClient((request) async {
      return http.Response('error', 500);
    });

    final result = await ApiService.sendBloodRequest(
      name: 'Carol',
      bloodType: 'O+',
      units: 1,
      contact: '789',
      purpose: 'Test',
      client: mockClient,
    );

    expect(result, isFalse);
  });
}
