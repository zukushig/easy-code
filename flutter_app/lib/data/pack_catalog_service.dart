import 'dart:async';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart' as crypto;
import 'package:http/http.dart' as http;
import '../models/codetree_models.dart';
import '../models/lesson_v2_models.dart';
import 'github_easy_code_repo.dart';

class PackDownloadException implements Exception {
  const PackDownloadException(this.message);

  final String message;

  @override
  String toString() => 'PackDownloadException: $message';
}

int _safeInt(dynamic value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

List<TermAlias> parseAliasEntries(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .map(TermAlias.fromJson)
      .where((entry) => entry.text.trim().isNotEmpty)
      .toList();
}

class PackCatalogEntry {
  const PackCatalogEntry({
    required this.packId,
    required this.titleZh,
    required this.category,
    required this.path,
    required this.topicCount,
    required this.termCount,
    required this.exampleCount,
  });

  final String packId;
  final String titleZh;
  final String category;
  final String path;
  final int topicCount;
  final int termCount;
  final int exampleCount;

  factory PackCatalogEntry.fromJson(Map<String, dynamic> json) {
    final packId = (json['packId'] ?? json['id'] ?? '').toString();
    final counts = json['counts'] is Map<String, dynamic>
        ? json['counts'] as Map<String, dynamic>
        : const <String, dynamic>{};
    // 上游目录中 core.seed 的种子包位于 content/seed/core.seed，其余包位于 content/packs/<packId>。
    final fallbackPath = packId == 'core.seed'
        ? 'content/seed/core.seed'
        : 'content/packs/$packId';
    final rawPath = json['path'];
    final relPath = rawPath is String && rawPath.trim().isNotEmpty
        ? rawPath.trim()
        : fallbackPath;
    return PackCatalogEntry(
      packId: packId,
      titleZh: _extractLocalized(json['title']) ?? _extractLocalized(json['titleZh']) ?? packId,
      category: (json['category'] ?? packId.split('.').first).toString(),
      path: relPath,
      topicCount: _safeInt(counts['topics'], _safeInt(json['topicCount'], 6)),
      termCount: _safeInt(counts['terms'], _safeInt(json['termCount'], 6)),
      exampleCount:
          _safeInt(counts['examples'], _safeInt(json['exampleCount'], 12)),
    );
  }

  static String? _extractLocalized(dynamic value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is Map) {
      final zh = value['zh-CN'] ?? value['zh'] ?? value['en'];
      if (zh != null && zh.toString().trim().isNotEmpty) {
        return zh.toString().trim();
      }
    }
    return null;
  }
}

class LoadedPackBundle {
  const LoadedPackBundle({
    required this.packId,
    required this.titleZh,
    required this.topics,
    required this.terms,
    required this.examples,
    this.edges = const [],
    this.lessons = const [],
  });

  final String packId;
  final String titleZh;
  final List<TopicItem> topics;
  final List<TermItem> terms;
  final List<CodeExample> examples;
  final List<PackEdge> edges;
  final List<LessonV2> lessons;

  Map<String, dynamic> toJson() => {
        'packId': packId,
        'titleZh': titleZh,
        'topics': [
          for (final t in topics)
            {
              'id': t.id,
              'titleZh': t.titleZh,
              'summaryZh': t.summaryZh,
              'difficulty': t.difficulty,
            },
        ],
        'terms': [
          for (final t in terms)
            {
              'id': t.id,
              'displayName': t.displayName,
              'definitionZh': t.definitionZh,
              'aliases': t.aliases,
              if (t.aliasEntries.isNotEmpty)
                'aliasEntries': [for (final a in t.aliasEntries) a.toJson()],
            },
        ],
        'examples': [
          for (final e in examples)
            {
              'id': e.id,
              'titleZh': e.titleZh,
              'explanationZh': e.explanationZh,
              'code': e.code,
              'expectedOutput': e.expectedOutput,
            },
        ],
        'edges': [for (final e in edges) e.toJson()],
        if (lessons.isNotEmpty)
          'lessons': [for (final l in lessons) l.toJson()],
      };

  factory LoadedPackBundle.fromJson(Map<String, dynamic> json) {
    final rawTopics =
        json['topics'] is List ? json['topics'] as List : const [];
    final rawTerms = json['terms'] is List ? json['terms'] as List : const [];
    final rawExamples =
        json['examples'] is List ? json['examples'] as List : const [];
    final rawEdges = json['edges'] is List ? json['edges'] as List : const [];
    final rawLessons =
        json['lessons'] is List ? json['lessons'] as List : const [];
    return LoadedPackBundle(
      packId: (json['packId'] ?? '').toString(),
      titleZh: (json['titleZh'] ?? '').toString(),
      topics: rawTopics
          .whereType<Map<String, dynamic>>()
          .map(
            (j) => TopicItem(
              id: (j['id'] ?? '').toString(),
              titleZh: (j['titleZh'] ?? '').toString(),
              summaryZh: (j['summaryZh'] ?? '').toString(),
              difficulty: (j['difficulty'] ?? 'beginner').toString(),
            ),
          )
          .toList(),
      terms: rawTerms.whereType<Map<String, dynamic>>().map((j) {
        final entries = j['aliasEntries'] is List
            ? parseAliasEntries(j['aliasEntries'])
            : parseAliasEntries(j['aliases']);
        return TermItem(
          id: (j['id'] ?? '').toString(),
          displayName: (j['displayName'] ?? '').toString(),
          definitionZh: (j['definitionZh'] ?? '').toString(),
          aliases: [for (final e in entries) e.text],
          aliasEntries: entries,
        );
      }).toList(),
      examples: rawExamples
          .whereType<Map<String, dynamic>>()
          .map(
            (j) => CodeExample(
              id: (j['id'] ?? '').toString(),
              titleZh: (j['titleZh'] ?? '').toString(),
              explanationZh: (j['explanationZh'] ?? '').toString(),
              code: (j['code'] ?? '').toString(),
              expectedOutput: (j['expectedOutput'] ?? '').toString(),
            ),
          )
          .toList(),
      edges: rawEdges
          .whereType<Map<String, dynamic>>()
          .map(PackEdge.fromJson)
          .where((e) => e.from.isNotEmpty && e.to.isNotEmpty)
          .toList(),
      lessons: rawLessons
          .whereType<Map<String, dynamic>>()
          .map(LessonV2.fromJson)
          .where((l) => l.id.isNotEmpty)
          .toList(),
    );
  }
}

class _ManifestFile {
  const _ManifestFile({required this.sha256, this.sizeBytes});

  final String sha256;
  final int? sizeBytes;
}

/// 从 GitHub 仓库 https://github.com/zukushig/easy-code 拉取全量知识包目录与单包内容。
class PackCatalogService {
  const PackCatalogService._();

  static final RegExp _pathSegmentPattern =
      RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$');

  /// 校验远端知识包路径：仅允许 `a/b/c` 形式的普通路径分段，拒绝 `..`、编码绕过与查询注入。
  static String _validatePackPath(String raw) {
    final clean = raw.trim().replaceAll(RegExp(r'^/+|/+$'), '');
    if (clean.isEmpty) {
      throw ArgumentError('知识包路径为空');
    }
    for (final segment in clean.split('/')) {
      if (segment.isEmpty ||
          segment == '.' ||
          segment == '..' ||
          !_pathSegmentPattern.hasMatch(segment)) {
        throw ArgumentError('拒绝不安全的知识包路径：$raw');
      }
    }
    return clean;
  }

  static List<TopicItem> parseTopics(List<dynamic> raw) {
    return raw.whereType<Map<String, dynamic>>().map((j) {
      return TopicItem(
        id: (j['id'] ?? '').toString(),
        titleZh: PackCatalogEntry._extractLocalized(j['title']) ?? '',
        summaryZh: PackCatalogEntry._extractLocalized(j['summary']) ?? '',
        difficulty: (j['difficulty'] ?? 'beginner').toString(),
      );
    }).toList();
  }

  static List<TermItem> parseTerms(List<dynamic> raw) {
    return raw.whereType<Map<String, dynamic>>().map((j) {
      final entries = parseAliasEntries(j['aliases']);
      return TermItem(
        id: (j['id'] ?? '').toString(),
        displayName: PackCatalogEntry._extractLocalized(j['name']) ??
            (j['displayName'] ?? j['term'] ?? '').toString(),
        definitionZh:
            PackCatalogEntry._extractLocalized(j['localizedDefinitions']) ??
                PackCatalogEntry._extractLocalized(j['definition']) ??
                '',
        aliases: [for (final e in entries) e.text],
        aliasEntries: entries,
      );
    }).toList();
  }

  static List<CodeExample> parseExamples(List<dynamic> raw) {
    return raw.whereType<Map<String, dynamic>>().map((j) {
      return CodeExample(
        id: (j['id'] ?? '').toString(),
        titleZh: PackCatalogEntry._extractLocalized(j['title']) ?? '',
        explanationZh:
            PackCatalogEntry._extractLocalized(j['explanation']) ?? '',
        code: (j['code'] ?? '').toString(),
        expectedOutput: (j['expectedOutput'] ?? '').toString(),
      );
    }).toList();
  }

  static List<PackEdge> parseEdges(List<dynamic> raw) {
    return raw
        .whereType<Map<String, dynamic>>()
        .map(PackEdge.fromJson)
        .where((e) => e.from.isNotEmpty && e.to.isNotEmpty)
        .toList();
  }

  static Future<List<PackCatalogEntry>> fetchCatalog({
    http.Client? client,
    String? baseUrl,
  }) async {
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    final rootBase = _resolveRawBaseUrl(baseUrl);
    try {
      final resp = await httpClient.get(
        Uri.parse('$rootBase/content/catalog-index.json'),
        headers: const {
          'Accept': 'application/json',
          'User-Agent': 'InkWeave-CodeTree-Flutter',
        },
      ).timeout(const Duration(seconds: 15));
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('HTTP ${resp.statusCode}');
      }
      return await compute(parseCatalogIndexJson, utf8.decode(resp.bodyBytes));
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  static Future<Map<String, _ManifestFile>> _fetchManifest(
    String rootBase,
    http.Client client,
  ) async {
    try {
      final resp = await client.get(
        Uri.parse('$rootBase/manifest.json'),
        headers: const {
          'Accept': 'application/json',
          'User-Agent': 'InkWeave-CodeTree-Flutter',
        },
      ).timeout(const Duration(seconds: 15));
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        return const {};
      }
      final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
      if (decoded is! Map<String, dynamic> || decoded['files'] is! List) {
        return const {};
      }
      final out = <String, _ManifestFile>{};
      for (final item
          in (decoded['files'] as List).whereType<Map<String, dynamic>>()) {
        final path = (item['path'] ?? '').toString();
        final sha = (item['sha256'] ?? '').toString();
        if (path.isEmpty || sha.isEmpty) continue;
        out[path] = _ManifestFile(
          sha256: sha.toLowerCase(),
          sizeBytes: item['sizeBytes'] is num
              ? (item['sizeBytes'] as num).toInt()
              : null,
        );
      }
      return out;
    } catch (_) {
      return const {};
    }
  }

  static Future<LoadedPackBundle> downloadPack(
    PackCatalogEntry entry, {
    http.Client? client,
    String? baseUrl,
  }) async {
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final cleanPath = _validatePackPath(entry.path);
      final rootBase = '${_resolveRawBaseUrl(baseUrl)}/$cleanPath';
      final base = '$rootBase/content';

      Future<http.Response> getFile(String url) => httpClient.get(
            Uri.parse(url),
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'InkWeave-CodeTree-Flutter',
            },
          ).timeout(const Duration(seconds: 15));

      Future<({List<dynamic> list, List<int> bytes})> fetchRequiredList(
        String file,
      ) async {
        final resp = await getFile('$base/$file');
        if (resp.statusCode < 200 || resp.statusCode >= 300) {
          throw PackDownloadException(
            '下载 $file 失败（HTTP ${resp.statusCode}）',
          );
        }
        final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
        if (decoded is! List) {
          throw PackDownloadException('$file 响应不是 JSON 数组');
        }
        return (list: decoded, bytes: resp.bodyBytes);
      }

      Future<List<dynamic>> fetchOptionalList(String file) async {
        try {
          final resp = await getFile('$base/$file');
          if (resp.statusCode < 200 || resp.statusCode >= 300) {
            return const [];
          }
          final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
          return decoded is List ? decoded : const [];
        } catch (_) {
          return const [];
        }
      }

      final results = await Future.wait([
        fetchRequiredList('topics.json'),
        fetchRequiredList('terms.json'),
        fetchRequiredList('examples.json'),
        fetchOptionalList('edges.json'),
        fetchOptionalList('lessons.json'),
      ]);
      final topicsResp = results[0] as ({List<dynamic> list, List<int> bytes});
      final termsResp = results[1] as ({List<dynamic> list, List<int> bytes});
      final examplesResp =
          results[2] as ({List<dynamic> list, List<int> bytes});
      final edgesRaw = results[3] as List<dynamic>;
      final lessonsRaw = results[4] as List<dynamic>;

      // 若上游提供 manifest.json，则校验必需文件的 SHA-256 与字节数，防止下载内容被篡改或截断。
      final manifest = await _fetchManifest(rootBase, httpClient);
      if (manifest.isNotEmpty) {
        void verify(String path, List<int> bytes) {
          final expected = manifest[path];
          if (expected == null) return;
          final actualSha = crypto.sha256.convert(bytes).toString();
          if (actualSha != expected.sha256) {
            throw PackDownloadException('$path 校验失败：SHA-256 与 manifest 不一致');
          }
          if (expected.sizeBytes != null &&
              expected.sizeBytes != bytes.length) {
            throw PackDownloadException('$path 校验失败：文件长度与 manifest 不一致');
          }
        }

        verify('content/topics.json', topicsResp.bytes);
        verify('content/terms.json', termsResp.bytes);
        verify('content/examples.json', examplesResp.bytes);
      }

      final topics = parseTopics(topicsResp.list);
      if (topics.isEmpty) {
        throw const PackDownloadException('知识包 topics.json 为空或格式无效');
      }
      return LoadedPackBundle(
        packId: entry.packId,
        titleZh: entry.titleZh,
        topics: topics,
        terms: parseTerms(termsResp.list),
        examples: parseExamples(examplesResp.list),
        edges: parseEdges(edgesRaw),
        lessons: lessonsRaw
            .whereType<Map<String, dynamic>>()
            .map(LessonV2.fromJson)
            .where((l) => l.id.isNotEmpty)
            .toList(),
      );
    } finally {
      if (shouldClose) httpClient.close();
    }
  }
}

/// 供 `compute` Isolate 后台调用的目录索引 JSON 解析函数（避免 400KB+ JSON 阻塞主线程）。
List<PackCatalogEntry> parseCatalogIndexJson(String raw) {
  final payload = jsonDecode(raw);
  if (payload is! Map<String, dynamic>) {
    throw const FormatException('目录响应不是 JSON 对象');
  }
  final rawPacks =
      payload['packs'] is List ? payload['packs'] as List : const [];
  return rawPacks
      .whereType<Map<String, dynamic>>()
      .map(PackCatalogEntry.fromJson)
      .where((p) => p.packId.isNotEmpty)
      .toList();
}

/// 将目录/知识包拉取异常转为可直接排查的中文原因。
String describeCatalogError(Object error) {
  if (error is TimeoutException) {
    return '请求超时（15 秒），当前网络可能无法直连 GitHub';
  }
  if (error is FormatException) {
    return '响应 JSON 格式异常：${error.message}';
  }
  if (error is PackDownloadException) {
    return error.message;
  }
  final msg = error.toString();
  final httpMatch = RegExp(r'HTTP\s+(\d{3})').firstMatch(msg);
  if (httpMatch != null) {
    final code = httpMatch.group(1);
    if (code == '404') return 'HTTP 404：仓库未公开或文件路径不存在';
    if (code == '403') return 'HTTP 403：访问受限或触发限流';
    return 'HTTP $code 异常';
  }
  if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
    return '网络或 DNS 解析失败，可尝试切换镜像源';
  }
  return '连接失败（${msg.replaceFirst('Exception: ', '')}）';
}

String _resolveRawBaseUrl(String? baseUrl) {
  final trimmed = (baseUrl ?? '').trim().replaceAll(RegExp(r'/+$'), '');
  if (trimmed.isNotEmpty && GitHubEasyCodeRepo.isSafeHttpsUrl(trimmed)) {
    return trimmed;
  }
  return GitHubEasyCodeRepo.rawBaseUrl;
}
