import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/codetree_models.dart';
import 'code_workbench_engine.dart';
import 'github_easy_code_repo.dart';

/// 远端受控代码沙箱配置（HTTPS-only，不含明文默认值）。
class RunnerConfig {
  const RunnerConfig({
    this.endpoint = '',
    this.apiKey = '',
    this.enabled = false,
  });

  final String endpoint;
  final String apiKey;
  final bool enabled;

  bool get isConfigured =>
      enabled &&
      endpoint.trim().isNotEmpty &&
      GitHubEasyCodeRepo.isSafeHttpsUrl(endpoint.trim());

  Map<String, dynamic> toJson() => {
        'endpoint': endpoint.trim(),
        'enabled': enabled,
        // 默认不序列化明文 apiKey，避免随学习备份泄露
      };

  factory RunnerConfig.fromJson(Map<String, dynamic> json) => RunnerConfig(
        endpoint: (json['endpoint'] ?? '').toString(),
        enabled: json['enabled'] == true,
      );
}

class _ResponseTooLargeException implements Exception {
  const _ResponseTooLargeException();
}

/// 可插拔远端受控沙箱运行后端（Direction A · v3.0.0 / v3.3.0 安全加固）：
/// - 协议：`POST <endpoint>` JSON `{ "code": "...", "language": "python" }`
/// - 响应：JSON `{ "stdout": "...", "stderr": "...", "exitCode": 0, "elapsedMs"?: 42, "errorLine"?: 2 }`
/// - 安全约束：强制 `https://`、禁用重定向（防止 Bearer Key 泄露至跳转主机）、超时 `12s`、
///   流式读取响应体上限 `maxResponseBytes`（默认 `128 KiB`）、单字段输出上限 `64 KiB`；
///   未配置或网络失败时自动回退至本地规则引擎并如实标记 `engineLabel`。
class RemoteSandboxRunnerBackend implements CodeRunnerBackend {
  RemoteSandboxRunnerBackend({
    required this.config,
    http.Client? client,
    CodeRunnerBackend? fallback,
    this.timeout = const Duration(seconds: 12),
    this.maxOutputBytes = 65536,
    int? maxResponseBytes,
  })  : _client = client,
        _fallback = fallback ?? const LocalRuleRunnerBackend(),
        maxResponseBytes = maxResponseBytes ?? (maxOutputBytes * 2);

  final RunnerConfig config;
  final http.Client? _client;
  final CodeRunnerBackend _fallback;
  final Duration timeout;
  final int maxOutputBytes;
  final int maxResponseBytes;

  @override
  String get label => config.isConfigured ? 'remote-sandbox' : _fallback.label;

  String _capOutput(String raw) {
    final bytes = utf8.encode(raw);
    if (bytes.length <= maxOutputBytes) return raw;
    final sliced = utf8.decode(
      bytes.sublist(0, maxOutputBytes),
      allowMalformed: true,
    );
    return '$sliced\n...[输出超出 ${maxOutputBytes ~/ 1024}KB 已截断]';
  }

  Future<List<int>> _readCappedStream(http.ByteStream stream, Duration remaining) async {
    final buffer = <int>[];
    final completer = Completer<List<int>>();
    late final StreamSubscription<List<int>> sub;
    sub = stream.listen(
      (chunk) {
        if (buffer.length + chunk.length > maxResponseBytes) {
          sub.cancel();
          if (!completer.isCompleted) {
            completer.completeError(const _ResponseTooLargeException());
          }
          return;
        }
        buffer.addAll(chunk);
      },
      onDone: () {
        if (!completer.isCompleted) completer.complete(buffer);
      },
      onError: (Object error, StackTrace st) {
        if (!completer.isCompleted) completer.completeError(error, st);
      },
      cancelOnError: true,
    );
    return completer.future.timeout(
      remaining,
      onTimeout: () {
        sub.cancel();
        throw TimeoutException('sandbox stream timeout');
      },
    );
  }

  Future<WorkbenchRunResult> _runFallback({
    required String code,
    required String language,
    required CodeExample? referenceExample,
    required String reason,
  }) async {
    final local = await _fallback.execute(
      code: code,
      language: language,
      referenceExample: referenceExample,
    );
    return WorkbenchRunResult(
      stdout: local.stdout,
      stderr: local.stderr,
      exitCode: local.exitCode,
      elapsedMs: local.elapsedMs,
      errorLine: local.errorLine,
      engineLabel: '${local.engineLabel} (回退:$reason)',
    );
  }

  @override
  Future<WorkbenchRunResult> execute({
    required String code,
    String language = 'python',
    CodeExample? referenceExample,
  }) async {
    final trimmedEndpoint = config.endpoint.trim();
    if (!config.enabled || trimmedEndpoint.isEmpty) {
      return _fallback.execute(
        code: code,
        language: language,
        referenceExample: referenceExample,
      );
    }
    if (!GitHubEasyCodeRepo.isSafeHttpsUrl(trimmedEndpoint)) {
      return _runFallback(
        code: code,
        language: language,
        referenceExample: referenceExample,
        reason: '仅允许HTTPS',
      );
    }

    final httpClient = _client ?? http.Client();
    final shouldClose = _client == null;
    final sw = Stopwatch()..start();
    try {
      final request = http.Request('POST', Uri.parse(trimmedEndpoint))
        ..followRedirects = false
        ..headers.addAll(<String, String>{
          'Content-Type': 'application/json; charset=utf-8',
          'Accept': 'application/json',
          'User-Agent': 'InkWeave-CodeTree-Flutter/3.15.0',
          if (config.apiKey.trim().isNotEmpty)
            'Authorization': 'Bearer ${config.apiKey.trim()}',
        })
        ..bodyBytes = utf8.encode(
          jsonEncode({
            'code': code,
            'language': language.trim().toLowerCase(),
          }),
        );

      final streamed = await httpClient.send(request).timeout(timeout);
      sw.stop();

      if (streamed.statusCode >= 300 && streamed.statusCode < 400) {
        final sub = streamed.stream.listen((_) {});
        await sub.cancel().timeout(
          const Duration(milliseconds: 200),
          onTimeout: () {},
        );
        return await _runFallback(
          code: code,
          language: language,
          referenceExample: referenceExample,
          reason: '已拒绝重定向(${streamed.statusCode})',
        );
      }

      if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
        final sub = streamed.stream.listen((_) {});
        await sub.cancel().timeout(
          const Duration(milliseconds: 200),
          onTimeout: () {},
        );
        return await _runFallback(
          code: code,
          language: language,
          referenceExample: referenceExample,
          reason: 'HTTP ${streamed.statusCode}',
        );
      }

      final remaining = timeout - sw.elapsed;
      if (remaining <= Duration.zero) {
        final sub = streamed.stream.listen((_) {});
        await sub.cancel().timeout(
          const Duration(milliseconds: 200),
          onTimeout: () {},
        );
        return await _runFallback(
          code: code,
          language: language,
          referenceExample: referenceExample,
          reason: '网络超时',
        );
      }
      final bodyBytes = await _readCappedStream(streamed.stream, remaining);
      final decoded = jsonDecode(utf8.decode(bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        return await _runFallback(
          code: code,
          language: language,
          referenceExample: referenceExample,
          reason: '响应格式无效',
        );
      }
      final stdout = _capOutput((decoded['stdout'] ?? '').toString());
      final stderr = _capOutput((decoded['stderr'] ?? '').toString());
      final exitCode = decoded['exitCode'] is num
          ? (decoded['exitCode'] as num).toInt()
          : (stderr.isEmpty ? 0 : 1);
      final elapsedMs = decoded['elapsedMs'] is num
          ? (decoded['elapsedMs'] as num).toInt()
          : sw.elapsedMilliseconds;
      final errorLine = decoded['errorLine'] is num
          ? (decoded['errorLine'] as num).toInt()
          : null;

      return WorkbenchRunResult(
        stdout: stdout,
        stderr: stderr,
        exitCode: exitCode,
        elapsedMs: elapsedMs,
        errorLine: errorLine,
        engineLabel: 'remote-sandbox',
      );
    } on _ResponseTooLargeException {
      sw.stop();
      return _runFallback(
        code: code,
        language: language,
        referenceExample: referenceExample,
        reason: '响应过大',
      );
    } on FormatException {
      sw.stop();
      return _runFallback(
        code: code,
        language: language,
        referenceExample: referenceExample,
        reason: '响应格式无效',
      );
    } catch (_) {
      sw.stop();
      return _runFallback(
        code: code,
        language: language,
        referenceExample: referenceExample,
        reason: '网络不可用',
      );
    } finally {
      if (shouldClose) httpClient.close();
    }
  }
}
