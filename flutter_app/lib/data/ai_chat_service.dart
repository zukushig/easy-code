import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/codetree_models.dart';
import 'code_workbench_engine.dart';
import 'github_easy_code_repo.dart';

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
    if (status == 404) return '接口地址不存在，请检查 Base URL';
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
