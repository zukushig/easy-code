import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/codetree_models.dart';
import 'github_easy_code_repo.dart';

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
    final counts = json['counts'] as Map<String, dynamic>? ?? const {};
    final relPath = (json['path'] ?? 'content/packs/$packId').toString();
    return PackCatalogEntry(
      packId: packId,
      titleZh: _extractLocalized(json['title']) ?? packId,
      category: (json['category'] ?? packId.split('.').first).toString(),
      path: relPath,
      topicCount: (counts['topics'] ?? json['topicCount'] ?? 6) as int,
      termCount: (counts['terms'] ?? json['termCount'] ?? 6) as int,
      exampleCount: (counts['examples'] ?? json['exampleCount'] ?? 12) as int,
    );
  }

  static String? _extractLocalized(dynamic value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    if (value is Map<String, dynamic>) {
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
  });

  final String packId;
  final String titleZh;
  final List<TopicItem> topics;
  final List<TermItem> terms;
  final List<CodeExample> examples;
  final List<PackEdge> edges;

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
      };

  factory LoadedPackBundle.fromJson(Map<String, dynamic> json) {
    final rawTopics = json['topics'] as List<dynamic>? ?? const [];
    final rawTerms = json['terms'] as List<dynamic>? ?? const [];
    final rawExamples = json['examples'] as List<dynamic>? ?? const [];
    final rawEdges = json['edges'] as List<dynamic>? ?? const [];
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
      terms: rawTerms
          .whereType<Map<String, dynamic>>()
          .map(
            (j) => TermItem(
              id: (j['id'] ?? '').toString(),
              displayName: (j['displayName'] ?? '').toString(),
              definitionZh: (j['definitionZh'] ?? '').toString(),
              aliases: (j['aliases'] as List<dynamic>? ?? const [])
                  .map((e) => e.toString())
                  .toList(),
            ),
          )
          .toList(),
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
    );
  }
}

/// 从 GitHub 仓库 https://github.com/zukushig/easy-code 拉取全量知识包目录与单包内容。
class PackCatalogService {
  const PackCatalogService._();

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
      final aliasesRaw = j['aliases'];
      final aliases = aliasesRaw is List
          ? aliasesRaw.map((e) => e.toString()).toList()
          : const <String>[];
      return TermItem(
        id: (j['id'] ?? '').toString(),
        displayName: PackCatalogEntry._extractLocalized(j['name']) ??
            (j['displayName'] ?? j['term'] ?? '').toString(),
        definitionZh: PackCatalogEntry._extractLocalized(j['localizedDefinitions']) ??
            PackCatalogEntry._extractLocalized(j['definition']) ??
            '',
        aliases: aliases,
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
  }) async {
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final resp = await httpClient
          .get(
            Uri.parse(GitHubEasyCodeRepo.catalogIndexUrl),
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'InkWeave-CodeTree-Flutter',
            },
          )
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('HTTP ${resp.statusCode}');
      }
      final payload =
          jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final rawPacks = (payload['packs'] as List<dynamic>? ?? const []);
      return rawPacks
          .whereType<Map<String, dynamic>>()
          .map(PackCatalogEntry.fromJson)
          .where((p) => p.packId.isNotEmpty)
          .toList();
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  static Future<LoadedPackBundle> downloadPack(
    PackCatalogEntry entry, {
    http.Client? client,
  }) async {
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final cleanPath = entry.path.trim().replaceAll(RegExp(r'^/+|/+$'), '');
      if (cleanPath.contains('..')) {
        throw ArgumentError('拒绝不安全的知识包路径：$cleanPath');
      }
      final base = '${GitHubEasyCodeRepo.rawBaseUrl}/$cleanPath/content';
      Future<List<dynamic>> fetchList(String file) async {
        final resp = await httpClient
            .get(
              Uri.parse('$base/$file'),
              headers: const {
                'Accept': 'application/json',
                'User-Agent': 'InkWeave-CodeTree-Flutter',
              },
            )
            .timeout(const Duration(seconds: 15));
        if (resp.statusCode < 200 || resp.statusCode >= 300) {
          return const [];
        }
        final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
        return decoded is List<dynamic> ? decoded : const [];
      }

      final results = await Future.wait([
        fetchList('topics.json'),
        fetchList('terms.json'),
        fetchList('examples.json'),
        fetchList('edges.json'),
      ]);

      return LoadedPackBundle(
        packId: entry.packId,
        titleZh: entry.titleZh,
        topics: parseTopics(results[0]),
        terms: parseTerms(results[1]),
        examples: parseExamples(results[2]),
        edges: parseEdges(results[3]),
      );
    } finally {
      if (shouldClose) httpClient.close();
    }
  }
}
