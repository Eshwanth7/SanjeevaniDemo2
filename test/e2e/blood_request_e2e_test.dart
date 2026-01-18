import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:sanjeevani/api/api_service.dart';

void main() {
  test('e2e: start server, post blood request, verify saved', () async {
    final serverDir = Directory('sanjeevani_server');
    expect(serverDir.existsSync(), isTrue, reason: 'sanjeevani_server folder must exist');

    final env = Map<String, String>.from(Platform.environment);
    env['PORT'] = '3001';

    final proc = await Process.start(
      'node',
      ['server.js'],
      workingDirectory: serverDir.path,
      environment: env,
      runInShell: true,
    );

    final stdoutLines = <String>[];
    final sub = proc.stdout.transform(utf8.decoder).listen((data) {
      stdoutLines.add(data);
    });

    final stderrLines = <String>[];
    final subErr = proc.stderr.transform(utf8.decoder).listen((data) {
      stderrLines.add(data);
    });

    // Wait for server to start by polling the /health endpoint
    final started = await _waitForHealth('http://localhost:3001/health', timeout: Duration(seconds: 10));
    expect(started, isTrue, reason: 'Node server did not start (health check failed)');

    // Call the API via ApiService (real HTTP)
    final sent = await ApiService.sendBloodRequest(
      name: 'E2E User',
      bloodType: 'B+',
      units: 1,
      contact: '000',
      purpose: 'E2E Test',
      baseUrl: 'http://localhost:3001',
    );

    expect(sent, isTrue);

    // Verify server saved it
    final res = await http.get(Uri.parse('http://localhost:3001/blood-requests'));
    expect(res.statusCode, 200);
    final list = jsonDecode(res.body) as List<dynamic>;
    final found = list.any((e) => (e as Map<String, dynamic>)['name'] == 'E2E User');
    expect(found, isTrue);

    // Cleanup: kill process
    proc.kill(ProcessSignal.sigint);

    await sub.cancel();
    await subErr.cancel();
    await proc.exitCode.timeout(Duration(seconds: 5));
  }, timeout: Timeout(Duration(seconds: 30)));
}

Future<bool> _waitForHealth(String url, {Duration timeout = const Duration(seconds: 5)}) async {
  final sw = Stopwatch()..start();
  while (sw.elapsed < timeout) {
    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) return true;
    } catch (_) {}
    await Future.delayed(const Duration(milliseconds: 200));
  }
  return false;
}

