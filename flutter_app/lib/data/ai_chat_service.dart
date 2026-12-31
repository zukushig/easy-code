import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/codetree_models.dart';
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

class AiChatReply {
  const AiChatReply({
    required this.content,
    required this.isLive,
    this.errorMessage,
  });

  final String content;
  final bool isLive;
  final String? errorMessage;
}

/// OpenAI 兼容 HTTPS 对话客户端：仅发送用户显式勾选的节点摘要与当前问题。
class AiChatService {
  const AiChatService._();

  static String buildEndpointUrl(String baseUrl) {
    final clean = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (clean.endsWith('/chat/completions')) return clean;
    if (clean.endsWith('/v1')) return '$clean/chat/completions';
    return '$clean/v1/chat/completions';
  }

  static Future<AiChatReply> ask({
    required String question,
    required List<TopicItem> selectedTopics,
    required AiEndpointConfig config,
    http.Client? client,
  }) async {
    final offlineFallback = selectedTopics.isEmpty
        ? '当前未配置在线 API，仅预览问题：「$question」。点击右上角「接口」配置 OpenAI 兼容地址与密钥即可联网解答。'
        : selectedTopics.map((t) => '【${t.titleZh}】${t.summaryZh}').join('\n\n');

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

    final contextText = selectedTopics.isEmpty
        ? '（用户未勾选任何知识节点，请直接回答问题）'
        : selectedTopics
            .map((t) => '- ${t.titleZh}：${t.summaryZh}')
            .join('\n');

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
                  'content': '你是玄猫格致（InkWeave）编程学习助手，请用简洁准确的中文解答，并优先结合用户提供的显式上下文。',
                },
                {
                  'role': 'user',
                  'content': '已选上下文：\n$contextText\n\n问题：$question',
                },
              ],
            }),
          )
          .timeout(const Duration(seconds: 25));

      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        return AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '接口返回异常（HTTP ${resp.statusCode}），已回退为离线上下文预览',
        );
      }

      final payload =
          jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final choices = payload['choices'] as List<dynamic>? ?? const [];
      if (choices.isEmpty) {
        return AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '接口未返回有效回复，已回退为离线上下文预览',
        );
      }
      final message =
          (choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>?;
      final content = message?['content']?.toString().trim() ?? '';
      if (content.isEmpty) {
        return AiChatReply(
          content: offlineFallback,
          isLive: false,
          errorMessage: '回复内容为空，已回退为离线上下文预览',
        );
      }
      return AiChatReply(content: content, isLive: true);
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
}
