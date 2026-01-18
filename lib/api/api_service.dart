import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'http://localhost:3000';

  static Future<bool> sendBloodRequest({
    required String name,
    required String bloodType,
    required int units,
    required String contact,
    required String purpose,
    http.Client? client,
    String? baseUrl,
  }) async {
    final c = client ?? http.Client();
    final usedBase = baseUrl ?? _baseUrl;

    final payload = {
      'name': name,
      'bloodGroup': bloodType,
      'hospital': null,
      'contact': contact,
      'purpose': purpose,
      'units': units,
    };

    const int maxAttempts = 3;
    int attempt = 0;

    while (attempt < maxAttempts) {
      try {
        // Updated endpoint to match backend's structured routes
        final uri = Uri.parse('$usedBase/api/blood/request');
        final res = await c.post(uri,
            body: jsonEncode(payload), headers: {'Content-Type': 'application/json'});

        if (res.statusCode == 201) {
          return true;
        }

        // Log non-201 response to help debugging
        // ignore: avoid_print
        print('sendBloodRequest non-201 status: ${res.statusCode}, body: ${res.body}');

        // For non-201 responses, try again (up to maxAttempts)
        attempt++;
        if (attempt < maxAttempts) {
          await Future.delayed(Duration(milliseconds: 200 * (1 << attempt)));
        }
      } catch (err) {
        // Network / unexpected error — retry with backoff
        // ignore: avoid_print
        print('sendBloodRequest error: $err');
        attempt++;
        if (attempt < maxAttempts) {
          await Future.delayed(Duration(milliseconds: 200 * (1 << attempt)));
        }
      }
    }

    return false;
  }

  /// Sends a booking to the backend and returns the saved booking object on success,
  /// or null on failure.
  static Future<Map<String, dynamic>?> sendBooking({
    required String name,
    required String contact,
    String? centerId,
    required String centerName,
    required List<Map<String, dynamic>> tests,
    required double total,
    DateTime? appointmentDate,
  }) async {
    final payload = {
      'name': name,
      'contact': contact,
      'centerId': centerId,
      'centerName': centerName,
      'tests': tests,
      'total': total,
      'appointmentDate': appointmentDate?.toIso8601String(),
    };

    final uri = Uri.parse('$_baseUrl/booking');
    final res = await http.post(uri, body: jsonEncode(payload), headers: {'Content-Type': 'application/json'});
    if (res.statusCode == 201) {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return (body['data'] as Map<String, dynamic>?);
    }
    return null;
  }
}
