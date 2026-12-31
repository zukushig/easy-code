import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/codetree_models.dart';

/// 统一从 GitHub 仓库 https://github.com/zukushig/easy-code 获取知识库与科技热点。
class GitHubEasyCodeRepo {
  const GitHubEasyCodeRepo._();

  static const String repoUrl = 'https://github.com/zukushig/easy-code';
  static const String rawBaseUrl =
      'https://raw.githubusercontent.com/zukushig/easy-code/main';
  static const String releasesDownloadBaseUrl =
      'https://github.com/zukushig/easy-code/releases/latest/download';
  static const String archiveZipUrl =
      'https://github.com/zukushig/easy-code/archive/refs/heads/main.zip';

  static const String catalogIndexUrl =
      '$rawBaseUrl/content/catalog-index.json';
  static const String techHotspotsUrl =
      '$rawBaseUrl/content/tech-hotspots-feed.json';

  static String normalizeEtag(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    var value = raw.trim();
    if (value.toUpperCase().startsWith('W/')) {
      value = value.substring(2).trim();
    }
    return value.replaceAll('"', '');
  }

  static bool isSafeHttpsUrl(String url) {
    final trimmed = url.trim();
    if (!trimmed.startsWith('https://')) return false;
    if (trimmed.contains(RegExp(r'\s'))) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme.toLowerCase() != 'https') return false;
    if (uri.host.isEmpty || uri.userInfo.isNotEmpty) return false;
    return true;
  }

  static Future<HotspotFetchResult> fetchTechHotspots({
    String? currentEtag,
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final normalized = normalizeEtag(currentEtag);
      final headers = <String, String>{
        'Accept': 'application/json',
        'User-Agent': 'InkWeave-CodeTree-Flutter',
        if (normalized.isNotEmpty) 'If-None-Match': '"$normalized"',
      };
      final response = await httpClient
          .get(Uri.parse(techHotspotsUrl), headers: headers)
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 304) {
        return const HotspotFetchResult.notModified();
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return HotspotFetchResult.fallback(
          '热点源响应异常（HTTP ${response.statusCode}），已保留本地离线快照',
        );
      }

      final payload =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final rawItems = (payload['items'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(TechHotspotItem.fromJson)
          .where((item) => isSafeHttpsUrl(item.url))
          .toList()
        ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

      final etag = normalizeEtag(
        response.headers['etag'] ?? payload['etag']?.toString(),
      );
      return HotspotFetchResult.updated(
        items: rawItems,
        etag: etag,
        modeLabel: 'github-live',
      );
    } catch (_) {
      return const HotspotFetchResult.fallback('当前网络不可用，已切换至本地离线精选热点');
    } finally {
      if (shouldClose) httpClient.close();
    }
  }
}

class HotspotFetchResult {
  const HotspotFetchResult._({
    required this.status,
    this.items = const [],
    this.etag = '',
    this.modeLabel = 'offline-curated',
    this.errorMessage,
  });

  const HotspotFetchResult.notModified()
      : this._(status: HotspotFetchStatus.notModified);

  const HotspotFetchResult.updated({
    required List<TechHotspotItem> items,
    required String etag,
    required String modeLabel,
  }) : this._(
          status: HotspotFetchStatus.updated,
          items: items,
          etag: etag,
          modeLabel: modeLabel,
        );

  const HotspotFetchResult.fallback(String message)
      : this._(
          status: HotspotFetchStatus.fallback,
          modeLabel: 'offline-fallback',
          errorMessage: message,
        );

  final HotspotFetchStatus status;
  final List<TechHotspotItem> items;
  final String etag;
  final String modeLabel;
  final String? errorMessage;
}

enum HotspotFetchStatus { updated, notModified, fallback }
