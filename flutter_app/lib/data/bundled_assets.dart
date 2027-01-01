import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Brightness;
import 'package:flutter/services.dart' show rootBundle;
import '../models/codetree_models.dart';
import '../models/lesson_v2_models.dart';
import 'github_easy_code_repo.dart';
import 'pack_catalog_service.dart';

/// 从 Flutter 内置 assets/ 加载原仓库整合后的真实离线资源（core.seed / 热点 / 564 套目录索引）。
class BundledAssets {
  const BundledAssets._();

  static const String icon192 = 'assets/icons/codetree-icon-192.png';
  static const String icon512 = 'assets/icons/codetree-icon-512.png';
  static const String iconDark192 = 'assets/icons/codetree-icon-dark-192.png';
  static const String iconDark512 = 'assets/icons/codetree-icon-dark-512.png';
  static const String iconForeground = 'assets/icons/codetree-icon-foreground.png';
  static const String iconForegroundDark =
      'assets/icons/codetree-icon-foreground-dark.png';

  static String brandIcon192(Brightness brightness) =>
      brightness == Brightness.dark ? iconDark192 : icon192;

  static String brandIcon512(Brightness brightness) =>
      brightness == Brightness.dark ? iconDark512 : icon512;
  static const String emptyIllustration = 'assets/illustrations/empty-state-mono.png';
  static const String errorIllustration = 'assets/illustrations/error-state-mono.png';
  static const String offlineIllustration = 'assets/illustrations/offline-state-mono.png';

  static Future<LoadedPackBundle?> loadCoreSeedPack() async {
    try {
      final results = await Future.wait([
        rootBundle.loadString('assets/data/core.seed/topics.json'),
        rootBundle.loadString('assets/data/core.seed/terms.json'),
        rootBundle.loadString('assets/data/core.seed/examples.json'),
        rootBundle.loadString('assets/data/core.seed/edges.json'),
      ]);
      final topicsRaw = jsonDecode(results[0]) as List<dynamic>;
      final termsRaw = jsonDecode(results[1]) as List<dynamic>;
      final examplesRaw = jsonDecode(results[2]) as List<dynamic>;
      final edgesRaw = jsonDecode(results[3]) as List<dynamic>;

      return LoadedPackBundle(
        packId: 'core.seed',
        titleZh: 'core.seed · 编程思维基石',
        topics: PackCatalogService.parseTopics(topicsRaw),
        terms: PackCatalogService.parseTerms(termsRaw),
        examples: PackCatalogService.parseExamples(examplesRaw),
        edges: PackCatalogService.parseEdges(edgesRaw),
      );
    } catch (_) {
      return null;
    }
  }

  static Future<List<PackCatalogEntry>> loadCatalogIndex() async {
    try {
      final raw = await rootBundle.loadString('assets/data/catalog-index.json');
      return await compute(parseCatalogIndexJson, raw);
    } catch (_) {
      return const [];
    }
  }

  static Future<List<TechHotspotItem>> loadOfflineHotspots() async {
    try {
      final raw =
          await rootBundle.loadString('assets/data/tech-hotspots-feed.json');
      final payload = jsonDecode(raw) as Map<String, dynamic>;
      final items = payload['items'] as List<dynamic>? ?? const [];
      return items
          .whereType<Map<String, dynamic>>()
          .map(TechHotspotItem.fromJson)
          .where((item) => GitHubEasyCodeRepo.isSafeHttpsUrl(item.url))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<List<LessonV2>> loadCoreSeedLessons() async {
    try {
      final raw =
          await rootBundle.loadString('assets/data/core.seed/lessons.json');
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(LessonV2.fromJson)
          .where((l) => l.id.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
