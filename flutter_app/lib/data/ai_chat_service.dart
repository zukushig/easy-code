import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/codetree_models.dart';
import 'code_workbench_engine.dart';
import 'github_easy_code_repo.dart';

/// 统一 AI 服务连接状态机，供 AI 页、词典与终端共享（R2-05）。
enum AiServiceState { unconfigured, connecting, connected, failed }

extension AiServiceStateLabel on AiServiceState {
  String get label => switch (this) {
        AiServiceState.unconfigured => '尚未连接模型',
        AiServiceState.connecting => '连接中',
        AiServiceState.connected => '已连接',
        AiServiceState.failed => '连接失败',
      };
}

class AiEndpointConfig {
  const AiEndpointConfig({
    this.baseUrl = '',
    this.model = 'gpt-4o-mini',
    this.apiKey = '',
  });

  final String baseUrl;
  final String model;
  final String apiKey;

  bool get isConfigured =>
      baseUrl.trim().isNotEmpty &&
      apiKey.trim().isNotEmpty &&
      GitHubEasyCodeRepo.isSafeHttpsUrl(baseUrl);
}

class AiChatTurn {
  const AiChatTurn({required this.role, required this.content});

  final String role;
  final String content;

  Map<String, dynamic> toJson() => {'role': role, 'content': content};
}

class AiChatReply {
  const AiChatReply({
    required this.content,
    required this.isLive,
    this.errorMessage,
    this.cancelled = false,
  });

  final String content;
  final bool isLive;
  final String? errorMessage;
  final bool cancelled;
}

/// OpenAI 兼容 HTTPS 对话客户端：仅发送用户显式勾选的节点摘要与当前问题。
class AiChatService {
  const AiChatService._();

  static const int defaultContextBudgetChars = 3000;
  static const int defaultHistoryTurns = 6;

  static String buildEndpointUrl(String baseUrl) {
    final clean = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean.endsWith('/chat/completions')) return clean;
    if (clean.endsWith('/v1')) return '$clean/chat/completions';
    return '$clean/v1/chat/completions';
  }

  /// 按字符预算拼接已选节点摘要，超出部分截断并注明，避免请求体过长被网关拒绝。
  static String buildContextText(
    List<TopicItem> selectedTopics, {
    int maxChars = defaultContextBudgetChars,
  }) {
    if (selectedTopics.isEmpty) {
      return '（用户未勾选任何知识节点，请直接回答问题）';
    }
    final buffer = StringBuffer();
    var omitted = 0;
    for (var i = 0; i < selectedTopics.length; i++) {
      final t = selectedTopics[i];
      final line = '- ${t.titleZh}：${t.summaryZh}';
      if (buffer.length + line.length + 1 > maxChars) {
        omitted = selectedTopics.length - i;
        break;
      }
      buffer.writeln(line);
    }
    if (omitted > 0) {
      buffer.writeln('（其余 $omitted 个已选节点因上下文预算限制已省略）');
    }
    return buffer.toString().trimRight();
  }

  static String _statusErrorHint(int status) {
    if (status == 401 || status == 403) {
      return '鉴权失败，请检查 API Key 与接口地址';
    }
    if (status == 404) return '接口地址不存在，请确认 Base URL 是否包含 /v1（勿重复填写 /chat/completions）';
    if (status == 429) return '请求过于频繁或额度不足，请稍后重试';
    if (status >= 500) return '服务端暂时不可用，请稍后重试';
    return '请检查接口配置';
  }

  static Future<AiChatReply> ask({
    required String question,
    required List<TopicItem> selectedTopics,
    required AiEndpointConfig config,
    http.Client? client,
    List<AiChatTurn> history = const [],
    int maxHistoryTurns = defaultHistoryTurns,
    int contextBudgetChars = defaultContextBudgetChars,
  }) async {
    final offlineFallback = selectedTopics.isEmpty
        ? '当前未配置在线 API，仅预览问题：「$question」。点击右上角「接口」配置 OpenAI 兼容地址与密钥即可联网解答。'
        : selectedTopics
            .map((t) => '【${t.titleZh}】${t.summaryZh}')
            .join('\n\n');

    if (!config.isConfigured) {
      return AiChatReply(content: offlineFallback, isLive: false);
    }

    final endpoint = buildEndpointUrl(config.baseUrl);
    if (!GitHubEasyCodeRepo.isSafeHttpsUrl(endpoint)) {
      return AiChatReply(
        content: offlineFallback,
        isLive: false,
        errorMessage: '仅支持安全的 HTTPS 接口地址',
      );
    }

    final contextText = buildContextText(
      selectedTopics,
      maxChars: contextBudgetChars,
    );
    final recentHistory = history
        .where((t) =>
            (t.role == 'user' || t.role == 'assistant') &&
            t.content.trim().isNotEmpty)
        .toList();
    final trimmedHistory = recentHistory.length > maxHistoryTurns
        ? recentHistory.sublist(recentHistory.length - maxHistoryTurns)
        : recentHistory;

    final messages = <Map<String, dynamic>>[
      {
        'role': 'system',
        'content': '你是玄猫格致（InkWeave）编程学习助手，请用简洁准确的中文解答，并优先结合用户提供的显式上下文。',
      },
      for (final turn in trimmedHistory)
        {'role': turn.role, 'content': turn.content.trim()},
      {
        'role': 'user',
        'content': '已选上下文：\n$contextText\n\n问题：$question',
      },
    ];

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final resp = await httpClient
          .post(
            Uri.parse(endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${config.apiKey.trim()}',
            },
            body: jsonEncode({
              'model': config.model.trim().isEmpty
                  ? 'gpt-4o-mini'
                  : config.model.trim(),
              'messages': messages,
            }),
          )
          .timeout(const Duration(seconds: 25));

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        return AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage:
              '接口返回异常（HTTP ${resp.statusCode}）：${_statusErrorHint(resp.statusCode)}，已回退为离线上下文预览',
        );
      }

      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        return AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '接口响应格式异常，已回退为离线上下文预览',
        );
      }
      final rawChoices = decoded['choices'];
      if (rawChoices is! List) {
        return AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '接口响应格式异常（choices 字段无效），已回退为离线上下文预览',
        );
      }
      final choices = rawChoices;
      if (choices.isEmpty) {
        return AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '接口未返回有效回复，已回退为离线上下文预览',
        );
      }
      final first = choices.first;
      final rawMsg = first is Map ? first['message'] : null;
      final message = rawMsg is Map ? rawMsg : null;
      final content = message?['content']?.toString().trim() ?? '';
      if (content.isEmpty) {
        return AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '回复内容为空，已回退为离线上下文预览',
        );
      }
      return AiChatReply(content: content, isLive: true);
    } on TimeoutException {
      return AiChatReply(
        content: offlineFallback,
        isLive: false,
        errorMessage: '请求超时（25 秒），已回退为离线上下文预览',
      );
    } on http.ClientException {
      return AiChatReply(
        content: offlineFallback,
        isLive: false,
        errorMessage: '网络连接失败或请求已取消，已回退为离线上下文预览',
      );
    } on SocketException {
      return AiChatReply(
        content: offlineFallback,
        isLive: false,
        errorMessage: '无法连接接口服务器，请检查网络，已回退为离线上下文预览',
      );
    } on FormatException {
      return AiChatReply(
        content: offlineFallback,
        isLive: false,
        errorMessage: '接口响应无法解析为 JSON，已回退为离线上下文预览',
      );
    } catch (_) {
      return AiChatReply(
        content: offlineFallback,
        isLive: false,
        errorMessage: '网络请求失败，已回退为离线上下文预览',
      );
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// 解析 OpenAI 兼容 SSE `data:` 行中的增量文本。返回 `null` 表示忽略或流结束标记。
  static String? parseSseContentDelta(String dataPayload) {
    final trimmed = dataPayload.trim();
    if (trimmed.isEmpty || trimmed == '[DONE]') return null;
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map) return null;
      final choices = decoded['choices'];
      if (choices is! List || choices.isEmpty) return null;
      final first = choices.first;
      if (first is! Map) return null;
      final delta = first['delta'];
      if (delta is Map) {
        final piece = delta['content'];
        if (piece is String && piece.isNotEmpty) return piece;
      }
      final message = first['message'];
      if (message is Map) {
        final piece = message['content'];
        if (piece is String && piece.isNotEmpty) return piece;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// SSE 流式对话：支持逐步渲染 Markdown 文本；若服务端返回普通 JSON 则自动单次解析。
  /// 取消或关闭 `client` 时保留已生成的半截内容并标记 `cancelled: true`。
  static Stream<AiChatReply> streamAsk({
    required String question,
    required List<TopicItem> selectedTopics,
    required AiEndpointConfig config,
    String extraContext = '',
    http.Client? client,
    List<AiChatTurn> history = const [],
    int maxHistoryTurns = defaultHistoryTurns,
    int contextBudgetChars = defaultContextBudgetChars,
  }) async* {
    final offlineFallback = selectedTopics.isEmpty && extraContext.trim().isEmpty
        ? '当前未配置在线接口。点击右上角「接口」配置 OpenAI 兼容地址与密钥即可联网问答。'
        : [
            for (final t in selectedTopics) '【${t.titleZh}】${t.summaryZh}',
            if (extraContext.trim().isNotEmpty) extraContext.trim(),
          ].join('\n\n');

    if (!config.isConfigured) {
      yield AiChatReply(content: offlineFallback, isLive: false);
      return;
    }

    final endpoint = buildEndpointUrl(config.baseUrl);
    if (!GitHubEasyCodeRepo.isSafeHttpsUrl(endpoint)) {
      yield AiChatReply(
        content: offlineFallback,
        isLive: false,
        errorMessage: '仅支持安全的 HTTPS 接口地址',
      );
      return;
    }

    final baseContext = buildContextText(
      selectedTopics,
      maxChars: contextBudgetChars,
    );
    final combinedContext = extraContext.trim().isEmpty
        ? baseContext
        : '$baseContext\n\n附加参考：\n${extraContext.trim()}';
    final recentHistory = history
        .where((t) =>
            (t.role == 'user' || t.role == 'assistant') &&
            t.content.trim().isNotEmpty)
        .toList();
    final trimmedHistory = recentHistory.length > maxHistoryTurns
        ? recentHistory.sublist(recentHistory.length - maxHistoryTurns)
        : recentHistory;

    final messages = <Map<String, dynamic>>[
      {
        'role': 'system',
        'content':
            '你是玄猫格致（InkWeave）编程学习助手，请用简洁准确的中文与清晰的 Markdown 解答，代码块标注语言，优先结合用户提供的上下文。',
      },
      for (final turn in trimmedHistory)
        {'role': turn.role, 'content': turn.content.trim()},
      {
        'role': 'user',
        'content': '已选上下文：\n$combinedContext\n\n问题：$question',
      },
    ];

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    final buffer = StringBuffer();
    try {
      final request = http.Request('POST', Uri.parse(endpoint))
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Accept': 'text/event-stream, application/json',
          'Authorization': 'Bearer ${config.apiKey.trim()}',
        })
        ..body = jsonEncode({
          'model': config.model.trim().isEmpty
              ? 'gpt-4o-mini'
              : config.model.trim(),
          'stream': true,
          'messages': messages,
        });

      final streamed =
          await httpClient.send(request).timeout(const Duration(seconds: 25));

      if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
        yield AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage:
              '接口返回异常（HTTP ${streamed.statusCode}）：${_statusErrorHint(streamed.statusCode)}，已保留本地摘要',
        );
        return;
      }

      final contentType =
          (streamed.headers['content-type'] ?? '').toLowerCase();
      if (!contentType.contains('text/event-stream')) {
        final rawBody =
            await streamed.stream.bytesToString(utf8).timeout(
                  const Duration(seconds: 25),
                );
        final decoded = jsonDecode(rawBody);
        if (decoded is Map<String, dynamic>) {
          final choices = decoded['choices'];
          if (choices is List && choices.isNotEmpty) {
            final first = choices.first;
            final msg = first is Map ? first['message'] : null;
            final text =
                msg is Map ? (msg['content']?.toString().trim() ?? '') : '';
            if (text.isNotEmpty) {
              yield AiChatReply(content: text, isLive: true);
              return;
            }
          }
        }
        yield AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '接口响应格式异常，已保留本地摘要',
        );
        return;
      }

      final lineStream = streamed.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .timeout(const Duration(seconds: 25));
      await for (final line in lineStream) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload == '[DONE]') break;
        final delta = parseSseContentDelta(payload);
        if (delta == null) continue;
        buffer.write(delta);
        yield AiChatReply(content: buffer.toString(), isLive: true);
      }

      if (buffer.isEmpty) {
        yield AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '回复内容为空，已保留本地摘要',
        );
      }
    } on TimeoutException {
      yield AiChatReply(
        content: buffer.isNotEmpty ? buffer.toString() : offlineFallback,
        isLive: buffer.isNotEmpty,
        errorMessage: buffer.isNotEmpty
            ? '流式响应超时，已保留已生成内容'
            : '请求超时（25 秒），已保留本地摘要',
      );
    } on http.ClientException {
      yield AiChatReply(
        content: buffer.isNotEmpty ? buffer.toString() : offlineFallback,
        isLive: buffer.isNotEmpty,
        cancelled: true,
        errorMessage: buffer.isNotEmpty ? '已停止生成' : '已取消或网络连接失败',
      );
    } on SocketException {
      yield AiChatReply(
        content: buffer.isNotEmpty ? buffer.toString() : offlineFallback,
        isLive: buffer.isNotEmpty,
        errorMessage: '无法连接接口服务器，请检查网络',
      );
    } on FormatException {
      yield AiChatReply(
        content: buffer.isNotEmpty ? buffer.toString() : offlineFallback,
        isLive: buffer.isNotEmpty,
        errorMessage: '接口响应无法解析',
      );
    } catch (_) {
      yield AiChatReply(
        content: buffer.isNotEmpty ? buffer.toString() : offlineFallback,
        isLive: buffer.isNotEmpty,
        errorMessage: '网络请求失败，已保留本地摘要',
      );
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// 快速验证当前接口配置连通性（仅发送极短探测消息，不写入上下文历史）。
  static Future<({bool ok, String message, int elapsedMs})> testConnection(
    AiEndpointConfig config, {
    http.Client? client,
  }) async {
    if (!config.isConfigured) {
      return (ok: false, message: '请填写 HTTPS Base URL 与 API Key', elapsedMs: 0);
    }
    final endpoint = buildEndpointUrl(config.baseUrl);
    if (!GitHubEasyCodeRepo.isSafeHttpsUrl(endpoint)) {
      return (ok: false, message: '仅支持安全的 HTTPS 接口地址', elapsedMs: 0);
    }
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    final sw = Stopwatch()..start();
    try {
      final resp = await httpClient
          .post(
            Uri.parse(endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${config.apiKey.trim()}',
            },
            body: jsonEncode({
              'model': config.model.trim().isEmpty
                  ? 'gpt-4o-mini'
                  : config.model.trim(),
              'max_tokens': 8,
              'messages': const [
                {'role': 'user', 'content': 'ping'},
              ],
            }),
          )
          .timeout(const Duration(seconds: 12));
      sw.stop();
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return (
          ok: true,
          message: '连接成功（${sw.elapsedMilliseconds} ms）',
          elapsedMs: sw.elapsedMilliseconds,
        );
      }
      return (
        ok: false,
        message: 'HTTP ${resp.statusCode}：${_statusErrorHint(resp.statusCode)}',
        elapsedMs: sw.elapsedMilliseconds,
      );
    } on TimeoutException {
      sw.stop();
      return (
        ok: false,
        message: '连接超时（12 秒）',
        elapsedMs: sw.elapsedMilliseconds,
      );
    } catch (_) {
      sw.stop();
      return (
        ok: false,
        message: '无法连接服务器，请检查地址与网络',
        elapsedMs: sw.elapsedMilliseconds,
      );
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// 结构化代码纠错与渐进式提示：仅发送当前代码、运行输出与参考示例，异常时自动回退本地诊断。
  static Future<WorkbenchDiagnosis> diagnoseCode({
    required String code,
    required WorkbenchRunResult runResult,
    required AiEndpointConfig config,
    CodeExample? referenceExample,
    http.Client? client,
  }) async {
    final localFallback = CodeWorkbenchEngine.diagnoseLocally(
      code: code,
      runResult: runResult,
      referenceExample: referenceExample,
    );
    if (!config.isConfigured) {
      return localFallback;
    }

    final endpoint = buildEndpointUrl(config.baseUrl);
    if (!GitHubEasyCodeRepo.isSafeHttpsUrl(endpoint)) {
      return localFallback;
    }

    final prompt = StringBuffer()
      ..writeln('请作为编程导师诊断以下代码，并严格只返回一段 JSON 对象，不要附加解释文字：')
      ..writeln('{"summary":"一句话结论","hint1":"方向提示（不剧透）","hint2":"定位到行号的原因","issueLine":null,"suggestedCode":"最小修复后的完整代码或null","followUp":"1句举一反三的微挑战"}')
      ..writeln()
      ..writeln('当前代码：')
      ..writeln(code)
      ..writeln()
      ..writeln('实际输出/报错（exit=${runResult.exitCode}）：')
      ..writeln(runResult.isSuccess ? runResult.stdout : runResult.stderr);
    if (referenceExample != null) {
      prompt
        ..writeln()
        ..writeln('预期输出：')
        ..writeln(referenceExample.expectedOutput);
    }

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final resp = await httpClient
          .post(
            Uri.parse(endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${config.apiKey.trim()}',
            },
            body: jsonEncode({
              'model': config.model.trim().isEmpty
                  ? 'gpt-4o-mini'
                  : config.model.trim(),
              'messages': [
                {
                  'role': 'system',
                  'content': '你是玄猫格致（InkWeave）IDE 诊断教练，只输出合法 JSON 对象。',
                },
                {'role': 'user', 'content': prompt.toString()},
              ],
            }),
          )
          .timeout(const Duration(seconds: 25));

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        return localFallback;
      }

      final payload =
          jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final choices = payload['choices'] as List<dynamic>? ?? const [];
      if (choices.isEmpty) return localFallback;
      final first = choices.first;
      if (first is! Map<String, dynamic>) return localFallback;
      final message = first['message'];
      if (message is! Map<String, dynamic>) return localFallback;
      var rawText = (message['content']?.toString() ?? '').trim();
      if (rawText.startsWith('```')) {
        rawText = rawText
            .replaceFirst(RegExp(r'^```(?:json)?\s*'), '')
            .replaceFirst(RegExp(r'\s*```$'), '')
            .trim();
      }
      final parsed = jsonDecode(rawText);
      if (parsed is! Map<String, dynamic>) return localFallback;

      final summary = parsed['summary']?.toString().trim() ?? '';
      if (summary.isEmpty) return localFallback;
      final suggested = parsed['suggestedCode']?.toString();
      return WorkbenchDiagnosis(
        summary: summary,
        hint1: parsed['hint1']?.toString().trim().isNotEmpty == true
            ? parsed['hint1'].toString().trim()
            : localFallback.hint1,
        hint2: parsed['hint2']?.toString().trim().isNotEmpty == true
            ? parsed['hint2'].toString().trim()
            : localFallback.hint2,
        issueLine: parsed['issueLine'] is int
            ? parsed['issueLine'] as int
            : localFallback.issueLine,
        suggestedCode: (suggested != null && suggested.trim().isNotEmpty)
            ? suggested
            : localFallback.suggestedCode,
        followUp: parsed['followUp']?.toString().trim().isNotEmpty == true
            ? parsed['followUp'].toString().trim()
            : localFallback.followUp,
        isFromAi: true,
      );
    } catch (_) {
      return localFallback;
    } finally {
      if (shouldClose) httpClient.close();
    }
  }
}
