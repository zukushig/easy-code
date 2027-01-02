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

/// 可插拔远端受控沙箱运行后端（Direction A · v3.0.0）：
/// - 协议：`POST <endpoint>` JSON `{ "code": "...", "language": "python" }`
/// - 响应：JSON `{ "stdout": "...", "stderr": "...", "exitCode": 0, "elapsedMs"?: 42, "errorLine"?: 2 }`
/// - 安全约束：强制 `https://`、超时 `12s`、输出上限 `64 KiB`；未配置或网络失败时自动回退至本地规则引擎并如实标记 `engineLabel`。
class RemoteSandboxRunnerBackend implements CodeRunnerBackend {
  RemoteSandboxRunnerBackend({
    required this.config,
    http.Client? client,
    CodeRunnerBackend? fallback,
    this.timeout = const Duration(seconds: 12),
    this.maxOutputBytes = 65536,
  })  : _client = client,
        _fallback = fallback ?? const LocalRuleRunnerBackend();

  final RunnerConfig config;
  final http.Client? _client;
  final CodeRunnerBackend _fallback;
  final Duration timeout;
  final int maxOutputBytes;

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
      final headers = <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
        'User-Agent': 'InkWeave-CodeTree-Flutter/3.0.0',
        if (config.apiKey.trim().isNotEmpty)
          'Authorization': 'Bearer ${config.apiKey.trim()}',
      };
      final body = utf8.encode(
        jsonEncode({
          'code': code,
          'language': language.trim().toLowerCase(),
        }),
      );
      final resp = await httpClient
          .post(Uri.parse(trimmedEndpoint), headers: headers, body: body)
          .timeout(timeout);
      sw.stop();

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        return await _runFallback(
          code: code,
          language: language,
          referenceExample: referenceExample,
          reason: 'HTTP ${resp.statusCode}',
        );
      }
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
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
