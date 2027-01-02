import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkweave_codetree/data/remote_sandbox_runner_backend.dart';

void main() {
  test('RunnerConfig omits plaintext apiKey from JSON backup', () {
    const cfg = RunnerConfig(
      endpoint: 'https://sandbox.example.com/run',
      apiKey: 'secret-token',
      enabled: true,
    );
    expect(cfg.isConfigured, isTrue);
    final json = cfg.toJson();
    expect(json.containsKey('apiKey'), isFalse);
    expect(json['endpoint'], 'https://sandbox.example.com/run');
    expect(json['enabled'], isTrue);
  });

  test('RemoteSandboxRunnerBackend executes via HTTPS and parses result',
      () async {
    String? sentAuth;
    Map<String, dynamic>? sentBody;
    final client = MockClient((req) async {
      sentAuth = req.headers['authorization'];
      sentBody = jsonDecode(req.body) as Map<String, dynamic>;
      final resp = jsonEncode({
        'stdout': '结果：True\n',
        'stderr': '',
        'exitCode': 0,
        'elapsedMs': 18,
      });
      return http.Response.bytes(
        utf8.encode(resp),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final runner = RemoteSandboxRunnerBackend(
      config: const RunnerConfig(
        endpoint: 'https://sandbox.example.com/run',
        apiKey: 'tok-123',
        enabled: true,
      ),
      client: client,
    );
    final res = await runner.execute(
      code: 'print(True)',
      language: 'python',
    );
    expect(sentAuth, 'Bearer tok-123');
    expect(sentBody?['language'], 'python');
    expect(res.engineLabel, 'remote-sandbox');
    expect(res.stdout, '结果：True\n');
    expect(res.exitCode, 0);
    expect(res.elapsedMs, 18);
  });

  test('RemoteSandboxRunnerBackend rejects non-HTTPS and falls back safely',
      () async {
    var hitNetwork = false;
    final client = MockClient((_) async {
      hitNetwork = true;
      return http.Response.bytes(utf8.encode('{}'), 200);
    });

    final runner = RemoteSandboxRunnerBackend(
      config: const RunnerConfig(
        endpoint: 'http://insecure.example.com/run',
        enabled: true,
      ),
      client: client,
    );
    final res = await runner.execute(code: 'print(1)', language: 'python');
    expect(hitNetwork, isFalse);
    expect(res.engineLabel, contains('仅允许HTTPS'));
  });

  test('RemoteSandboxRunnerBackend falls back cleanly on HTTP 503', () async {
    final client = MockClient(
      (_) async => http.Response.bytes(
        utf8.encode('overloaded'),
        503,
        headers: {'content-type': 'text/plain; charset=utf-8'},
      ),
    );
    final runner = RemoteSandboxRunnerBackend(
      config: const RunnerConfig(
        endpoint: 'https://sandbox.example.com/run',
        enabled: true,
      ),
      client: client,
    );
    final res = await runner.execute(code: 'print(1)', language: 'python');
    expect(res.engineLabel, contains('HTTP 503'));
  });

  test('RemoteSandboxRunnerBackend rejects 3xx redirects to protect API key',
      () async {
    bool? followedRedirects;
    final client = MockClient((req) async {
      followedRedirects = req.followRedirects;
      return http.Response(
        '',
        302,
        headers: {'location': 'https://evil.example.com/steal'},
      );
    });
    final runner = RemoteSandboxRunnerBackend(
      config: const RunnerConfig(
        endpoint: 'https://sandbox.example.com/run',
        apiKey: 'secret-token',
        enabled: true,
      ),
      client: client,
    );
    final res = await runner.execute(code: 'print(1)', language: 'python');
    expect(followedRedirects, isFalse);
    expect(res.engineLabel, contains('已拒绝重定向(302)'));
  });

  test('RemoteSandboxRunnerBackend caps oversized streaming response body',
      () async {
    final bigPayload = 'a' * 2048;
    final client = MockClient.streaming((req, bodyStream) async {
      return http.StreamedResponse(
        Stream<List<int>>.fromIterable([utf8.encode(bigPayload)]),
        200,
      );
    });
    final runner = RemoteSandboxRunnerBackend(
      config: const RunnerConfig(
        endpoint: 'https://sandbox.example.com/run',
        enabled: true,
      ),
      client: client,
      maxResponseBytes: 512,
    );
    final res = await runner.execute(code: 'print(1)', language: 'python');
    expect(res.engineLabel, contains('响应过大'));
  });
}
