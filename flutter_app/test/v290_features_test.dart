import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inkweave_codetree/data/bundled_assets.dart';
import 'package:inkweave_codetree/data/pack_catalog_service.dart';
import 'package:inkweave_codetree/data/review_scheduler.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/theme/ink_weave_tokens.dart';
import 'package:inkweave_codetree/widgets/knowledge_cloud_view.dart';
import 'package:inkweave_codetree/widgets/ink_heatmap_card.dart';

void main() {
  test('InkWeaveTokens.packCount aligns with 564 packs', () {
    expect(InkWeaveTokens.packCount, 564);
  });

  test('BundledAssets returns matching light and dark water-ink icons', () {
    expect(
      BundledAssets.brandIcon192(Brightness.light),
      'assets/icons/codetree-icon-192.png',
    );
    expect(
      BundledAssets.brandIcon192(Brightness.dark),
      'assets/icons/codetree-icon-dark-192.png',
    );
    expect(
      BundledAssets.brandIcon512(Brightness.dark),
      'assets/icons/codetree-icon-dark-512.png',
    );
  });

  testWidgets('InkHeatmapCard aggregates due topics, terms, and active days',
      (tester) async {
    final now = DateTime.utc(2027, 1, 2, 10);
    final states = <String, ReviewState>{
      't1': ReviewState(
        topicId: 't1',
        difficulty: 5.0,
        stabilityDays: 1.0,
        reps: 1,
        lapses: 0,
        lastReviewedAt: now.subtract(const Duration(days: 1)),
        dueAt: now.subtract(const Duration(hours: 1)),
      ),
      'term:k1': ReviewState(
        topicId: 'term:k1',
        difficulty: 4.5,
        stabilityDays: 2.0,
        reps: 2,
        lapses: 0,
        lastReviewedAt: now,
        dueAt: now.subtract(const Duration(minutes: 5)),
      ),
    };

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InkHeatmapCard(reviewStates: states, now: now),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('今日待复习 2 项'), findsOneWidget);
    expect(find.text('跨包待复习 · 微课节点 1 · 术语词条 1'), findsOneWidget);
    expect(find.text('活跃 2 天'), findsOneWidget);
  });

  test('fetchCatalogWithEtag falls back to jsDelivr CDN on primary failure',
      () async {
    final requestedHosts = <String>[];
    final mockClient = MockClient((req) async {
      requestedHosts.add(req.url.host);
      if (req.url.host == 'raw.githubusercontent.com') {
        return http.Response('upstream timeout', 503);
      }
      final payload = jsonEncode({
        'packs': [
          {
            'packId': 'core.seed',
            'title': {'zh-CN': '编程思维基石', 'en': 'Core Seed'},
            'version': '2.0.0',
            'etag': '0123456789abcdef',
            'paths': [
              {
                'id': 'path.core-seed',
                'title': {'zh-CN': '核心入门', 'en': 'Core Intro'},
                'estimatedMinutes': 30,
              },
            ],
            'counts': {
              'topics': 3,
              'terms': 6,
              'examples': 3,
              'edges': 2,
              'paths': 1,
            },
          },
        ],
      });
      return http.Response.bytes(
        utf8.encode(payload),
        200,
        headers: {
          'content-type': 'application/json; charset=utf-8',
          'etag': '"v293"',
        },
      );
    });

    final res = await PackCatalogService.fetchCatalogWithEtag(
      client: mockClient,
      ifNoneMatch: '"old-etag"',
    );
    expect(requestedHosts, [
      'raw.githubusercontent.com',
      'cdn.jsdelivr.net',
    ]);
    expect(res.entries.length, 1);
    expect(res.sourceUrl, contains('cdn.jsdelivr.net'));
    expect(res.etag, '"v293"');
  });

  test('downloadPack aborts immediately on SHA-256 mismatch without fallback',
      () async {
    final requestedHosts = <String>[];
    final mockClient = MockClient((req) async {
      requestedHosts.add(req.url.host);
      if (req.url.path.endsWith('/manifest.json')) {
        final manifest = jsonEncode({
          'files': [
            {
              'path': 'content/topics.json',
              'sha256':
                  '0000000000000000000000000000000000000000000000000000000000000000',
            },
          ],
        });
        return http.Response.bytes(
          utf8.encode(manifest),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      if (req.url.path.endsWith('/topics.json')) {
        final topics = jsonEncode([
          {
            'id': 't1',
            'titleZh': '变量',
            'summaryZh': '绑定名称与值',
            'difficulty': 'beginner',
          },
        ]);
        return http.Response.bytes(
          utf8.encode(topics),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      return http.Response.bytes(
        utf8.encode('[]'),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    const entry = PackCatalogEntry(
      packId: 'core.seed',
      titleZh: '种子包',
      category: 'core',
      path: 'content/seed/core.seed',
      topicCount: 1,
      termCount: 0,
      exampleCount: 0,
    );

    await expectLater(
      PackCatalogService.downloadPack(entry, client: mockClient),
      throwsA(isA<PackDownloadException>()),
    );
    expect(requestedHosts.every((h) => h == 'raw.githubusercontent.com'), isTrue);
  });

  testWidgets('KnowledgeCloudView settles cleanly after finite ambient breath',
      (tester) async {
    const topics = [
      TopicItem(
        id: 't1',
        titleZh: '起点',
        summaryZh: '核心节点',
        difficulty: 'beginner',
      ),
      TopicItem(
        id: 't2',
        titleZh: '进阶',
        summaryZh: '后续节点',
        difficulty: 'intermediate',
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KnowledgeCloudView(
            topics: topics,
            edges: const [PackEdge(from: 't1', to: 't2', relation: 'next')],
            focusedId: 't1',
            onSelectTopic: (_) {},
          ),
        ),
      ),
    );
    // 2 轮有限呼吸总时长 5.2s，pumpAndSettle 必须能自然收敛而非超时
    await tester.pumpAndSettle(const Duration(milliseconds: 200));
    expect(find.text('起点'), findsOneWidget);
    expect(find.text('进阶'), findsOneWidget);
  });
}
