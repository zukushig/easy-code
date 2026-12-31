import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkweave_codetree/data/ai_chat_service.dart';
import 'package:inkweave_codetree/data/local_store.dart';
import 'package:inkweave_codetree/data/pack_catalog_service.dart';
import 'package:inkweave_codetree/data/review_scheduler.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/screens/learn_screen.dart';
import 'package:inkweave_codetree/screens/profile_screen.dart';
import 'package:inkweave_codetree/theme/ink_weave_theme.dart';
import 'package:inkweave_codetree/widgets/knowledge_cloud_view.dart';
import 'package:inkweave_codetree/widgets/text_input_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: InkWeaveTheme.light(),
      home: Scaffold(body: child),
    );

void main() {
  group('TermAlias 与真实 terms.json 解析', () {
    test('解析真实 core.seed 别名对象为可读文本并生成本地化名称', () {
      final raw = File('assets/data/core.seed/terms.json').readAsStringSync();
      final terms = PackCatalogService.parseTerms(
        jsonDecode(raw) as List<dynamic>,
      );
      expect(terms, hasLength(18));
      final program = terms.firstWhere((t) => t.id == 'term.program');
      expect(program.displayName, 'program');
      expect(program.localizedName, '程序');
      expect(program.aliases, ['程序', 'program']);
      expect(program.aliasEntries.first.locale, 'zh-CN');
      expect(program.definitionZh, contains('指令序列'));
      for (final term in terms) {
        expect(term.aliases, isNotEmpty, reason: term.id);
        expect(
          term.aliases.any((a) => a.contains('locale') || a.startsWith('{')),
          isFalse,
          reason: '${term.id} 别名不应是对象 toString 乱码',
        );
        expect(term.localizedName, isNotEmpty);
      }
    });

    test('兼容历史纯字符串别名格式', () {
      final terms = PackCatalogService.parseTerms([
        {
          'id': 't1',
          'displayName': '作用域',
          'definitionZh': '名称可见范围',
          'aliases': ['scope', 'lexical scope'],
        },
      ]);
      expect(terms.single.aliases, ['scope', 'lexical scope']);
      expect(terms.single.localizedName, '作用域');
    });
  });

  group('PackCatalogService 严格化', () {
    test('core.seed 缺省路径回落到 content/seed/core.seed 且 counts 容错', () {
      final seed = PackCatalogEntry.fromJson({
        'packId': 'core.seed',
        'title': {'zh-CN': '编程思维基石'},
      });
      expect(seed.path, 'content/seed/core.seed');
      expect(seed.topicCount, 6);

      final numeric = PackCatalogEntry.fromJson({
        'packId': 'pack.x',
        'title': 'X',
        'counts': {'topics': '12', 'terms': null, 'examples': 3.0},
      });
      expect(numeric.path, 'content/packs/pack.x');
      expect(numeric.topicCount, 12);
      expect(numeric.termCount, 6);
      expect(numeric.exampleCount, 3);
    });

    test('fetchCatalog 非 2xx 抛错而非返回空列表', () async {
      final client = MockClient((_) async => http.Response('bad', 502));
      await expectLater(
        PackCatalogService.fetchCatalog(client: client),
        throwsA(isA<Exception>()),
      );
    });

    test('必需文件 404 抛出明确 PackDownloadException', () async {
      const entry = PackCatalogEntry(
        packId: 'pack.x',
        titleZh: 'X',
        category: 'x',
        path: 'content/packs/pack.x',
        topicCount: 1,
        termCount: 1,
        exampleCount: 1,
      );
      final client = MockClient((req) async {
        if (req.url.path.endsWith('topics.json')) {
          return http.Response('not found', 404);
        }
        return http.Response('[]', 200);
      });
      await expectLater(
        PackCatalogService.downloadPack(entry, client: client),
        throwsA(
          isA<PackDownloadException>().having(
            (e) => e.message,
            'message',
            allOf(contains('topics.json'), contains('404')),
          ),
        ),
      );
    });

    test('topics 非数组或空数组被拒绝', () async {
      const entry = PackCatalogEntry(
        packId: 'pack.x',
        titleZh: 'X',
        category: 'x',
        path: 'content/packs/pack.x',
        topicCount: 1,
        termCount: 1,
        exampleCount: 1,
      );
      Future<LoadedPackBundle> run(String topicsBody) {
        final client = MockClient((req) async {
          if (req.url.path.endsWith('topics.json')) {
            return http.Response(topicsBody, 200);
          }
          return http.Response('[]', 200);
        });
        return PackCatalogService.downloadPack(entry, client: client);
      }

      await expectLater(
        run('{"not":"a list"}'),
        throwsA(isA<PackDownloadException>()),
      );
      await expectLater(
        run('[]'),
        throwsA(
          isA<PackDownloadException>().having(
            (e) => e.message,
            'message',
            contains('topics.json'),
          ),
        ),
      );
    });

    test('manifest SHA-256 不匹配时拒绝下载', () async {
      const entry = PackCatalogEntry(
        packId: 'pack.x',
        titleZh: 'X',
        category: 'x',
        path: 'content/packs/pack.x',
        topicCount: 1,
        termCount: 1,
        exampleCount: 1,
      );
      final topicsBody = jsonEncode([
        {
          'id': 't1',
          'title': {'zh-CN': '节点'}
        },
      ]);
      final client = MockClient((req) async {
        if (req.url.path.endsWith('manifest.json')) {
          return http.Response(
            jsonEncode({
              'files': [
                {
                  'path': 'content/topics.json',
                  'sha256': 'deadbeef',
                  'sizeBytes': topicsBody.length,
                },
              ],
            }),
            200,
          );
        }
        if (req.url.path.endsWith('topics.json')) {
          return http.Response.bytes(utf8.encode(topicsBody), 200);
        }
        return http.Response('[]', 200);
      });
      await expectLater(
        PackCatalogService.downloadPack(entry, client: client),
        throwsA(
          isA<PackDownloadException>().having(
            (e) => e.message,
            'message',
            contains('SHA-256'),
          ),
        ),
      );
    });

    test('拒绝带查询串、编码字符与空分段的路径', () {
      for (final bad in [
        'content/packs/x?token=1',
        'content/%2e%2e/x',
        'content//packs/x',
        'content/packs/../x',
      ]) {
        final entry = PackCatalogEntry(
          packId: 'bad',
          titleZh: 'bad',
          category: 'bad',
          path: bad,
          topicCount: 1,
          termCount: 1,
          exampleCount: 1,
        );
        expect(
          () => PackCatalogService.downloadPack(entry),
          throwsA(isA<ArgumentError>()),
          reason: bad,
        );
      }
    });
  });

  group('LocalStore 改进', () {
    test('每日学习进度跨天清零并支持累加', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await LocalStore.open();
      expect(store.dailyStudiedCount, 0);
      await store.incrementDailyStudied();
      expect(store.dailyStudiedCount, 1);
      await store.incrementDailyStudied(2);
      expect(store.dailyStudiedCount, 3);

      SharedPreferences.setMockInitialValues({
        'state_daily_study_date': '2000-01-01',
        'state_daily_study_count': 9,
      });
      final stale = await LocalStore.open();
      expect(stale.dailyStudiedCount, 0);
    });

    test('dailyGoal 读取与写入都钳制在 1..99', () async {
      SharedPreferences.setMockInitialValues({'pref_daily_goal': 500});
      final store = await LocalStore.open();
      expect(store.dailyGoal, 99);
      await store.setDailyGoal(0);
      expect(store.dailyGoal, 1);
      await store.setDailyGoal(42);
      expect(store.dailyGoal, 42);
    });

    test('备份先校验 schemaVersion 再原子写入，非法结构不改动现有数据', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await LocalStore.open();
      await store.setMasteredIds({'keep'});
      await store.setDailyGoal(6);

      expect(await store.importBackupJson('{"schemaVersion": 999}'), isFalse);
      expect(await store.importBackupJson('{"preferences": {}}'), isFalse);
      final malformed = jsonEncode({
        'schemaVersion': 1,
        'preferences': ['not-map'],
        'state': {
          'masteredIds': ['replaced'],
        },
      });
      expect(await store.importBackupJson(malformed), isFalse);
      expect(store.masteredIds, {'keep'});
      expect(store.dailyGoal, 6);
    });

    test('导入时 dailyGoal 钳制且损坏的单条复习记录被跳过', () async {
      SharedPreferences.setMockInitialValues({});
      final store = await LocalStore.open();
      final valid = ReviewState(
        topicId: 't_ok',
        difficulty: 5,
        stabilityDays: 3,
        reps: 2,
        lapses: 0,
        lastReviewedAt: DateTime.utc(2026, 12, 1),
        dueAt: DateTime.utc(2026, 12, 10),
      );
      final backup = jsonEncode({
        'schemaVersion': 1,
        'preferences': {'dailyGoal': 500},
        'state': {
          'reviewStates': {
            't_ok': valid.toJson(),
            't_bad': {'topicId': 't_bad', 'difficulty': 'oops'},
          },
        },
      });
      expect(await store.importBackupJson(backup), isTrue);
      expect(store.dailyGoal, 99);
      expect(store.reviewStates.keys, ['t_ok']);
    });

    test('API Key 使用安全存储并迁移旧版明文偏好，且不写入备份', () async {
      FlutterSecureStorage.setMockInitialValues({});
      SharedPreferences.setMockInitialValues({
        'pref_ai_api_key': 'sk-legacy',
      });
      final store = await LocalStore.open();
      expect(store.aiApiKey, 'sk-legacy');
      expect(store.exportBackupJson(), isNot(contains('sk-legacy')));

      await store.setAiApiKey('sk-new-secret');
      expect(store.aiApiKey, 'sk-new-secret');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('pref_ai_api_key'), isNull);

      final reopened = await LocalStore.open();
      expect(reopened.aiApiKey, 'sk-new-secret');
    });
  });

  group('AiChatService 多轮与错误分类', () {
    const cfg = AiEndpointConfig(
      baseUrl: 'https://api.example.com',
      model: 'gpt-4o-mini',
      apiKey: 'sk-test',
    );

    test('携带历史消息并按预算截断上下文', () async {
      Map<String, dynamic>? sentBody;
      final client = MockClient((req) async {
        sentBody = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': '回答'},
                },
              ],
            }),
          ),
          200,
        );
      });
      final topics = [
        for (int i = 0; i < 12; i++)
          TopicItem(
            id: 't$i',
            titleZh: '节点$i',
            summaryZh: '很长的摘要' * 20,
            difficulty: 'beginner',
          ),
      ];
      final reply = await AiChatService.ask(
        question: '继续讲',
        selectedTopics: topics,
        config: cfg,
        client: client,
        contextBudgetChars: 120,
        history: const [
          AiChatTurn(role: 'user', content: '上一问'),
          AiChatTurn(role: 'assistant', content: '上一答'),
        ],
      );
      expect(reply.isLive, isTrue);
      final messages =
          (sentBody!['messages'] as List).cast<Map<String, dynamic>>();
      expect(messages, hasLength(4)); // system + 1 轮历史 + 当前问题
      expect(messages[1]['content'], '上一问');
      expect(messages[2]['content'], '上一答');
      expect(messages.last['content'] as String, contains('已省略'));
    });

    test('401 返回鉴权提示并保留状态码', () async {
      final client =
          MockClient((_) async => http.Response('unauthorized', 401));
      final reply = await AiChatService.ask(
        question: 'q',
        selectedTopics: const [],
        config: cfg,
        client: client,
      );
      expect(reply.isLive, isFalse);
      expect(reply.errorMessage, contains('401'));
      expect(reply.errorMessage, contains('鉴权'));
    });
  });

  group('UI 改进', () {
    testWidgets('知识云图区分前置/后续/关联三类关系', (tester) async {
      String? selected;
      const topics = [
        TopicItem(
            id: 't1', titleZh: '变量', summaryZh: 's1', difficulty: 'beginner'),
        TopicItem(
            id: 't2', titleZh: '函数', summaryZh: 's2', difficulty: 'beginner'),
        TopicItem(
            id: 't3',
            titleZh: '闭包',
            summaryZh: 's3',
            difficulty: 'intermediate'),
        TopicItem(
            id: 't4', titleZh: '递归', summaryZh: 's4', difficulty: 'advanced'),
        TopicItem(
            id: 't5', titleZh: '模块', summaryZh: 's5', difficulty: 'beginner'),
      ];
      const edges = [
        PackEdge(from: 't1', to: 't2', relation: 'prerequisite'),
        PackEdge(from: 't2', to: 't3', relation: 'prerequisite'),
        PackEdge(from: 't2', to: 't4', relation: 'related'),
        PackEdge(from: 't2', to: 't5', relation: 'appliedIn'),
      ];
      await tester.pumpWidget(
        _wrap(
          KnowledgeCloudView(
            topics: topics,
            edges: edges,
            focusedId: 't2',
            onSelectTopic: (id) => selected = id,
          ),
        ),
      );
      expect(find.text('前置 1 · 后续 1 · 关联 2'), findsOneWidget);
      expect(find.text('前置 · 变量'), findsOneWidget);
      expect(find.text('后续 · 闭包'), findsOneWidget);
      expect(find.text('关联 · 递归'), findsOneWidget);
      expect(find.text('关联 · 模块'), findsOneWidget);
      await tester.tap(find.text('关联 · 递归'));
      expect(selected, 't4');
    });

    testWidgets('LearnScreen 待复习计数只统计当前知识包', (tester) async {
      const topics = [
        TopicItem(
            id: 'a1', titleZh: '当前节点一', summaryZh: 's', difficulty: 'beginner'),
        TopicItem(
            id: 'a2', titleZh: '当前节点二', summaryZh: 's', difficulty: 'advanced'),
      ];
      final due = ReviewState(
        topicId: 'a1',
        difficulty: 5,
        stabilityDays: 1,
        reps: 0,
        lapses: 0,
        lastReviewedAt: DateTime.utc(2020, 1, 1),
        dueAt: DateTime.utc(2020, 1, 2),
      );
      final foreignDue = ReviewState(
        topicId: 'other.pack.topic',
        difficulty: 5,
        stabilityDays: 1,
        reps: 0,
        lapses: 0,
        lastReviewedAt: DateTime.utc(2020, 1, 1),
        dueAt: DateTime.utc(2020, 1, 2),
      );
      await tester.pumpWidget(
        _wrap(
          LearnScreen(
            topics: topics,
            activePackTitle: '当前包',
            masteredIds: const {},
            bookmarkedIds: const {},
            dailyGoal: 5,
            reviewStates: {'a1': due, 'other.pack.topic': foreignDue},
            onToggleMastered: (_) {},
            onToggleBookmark: (_) {},
            onOpenHotspots: () {},
            onOpenCatalog: () {},
            onShowToast: (_) {},
          ),
        ),
      );
      await tester.scrollUntilVisible(
        find.text('待复习 (1)'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('待复习 (1)'), findsOneWidget);
      expect(find.text('高阶'), findsOneWidget);
    });

    testWidgets('ProfileScreen 每日目标使用当天学习计数而非累计掌握数', (tester) async {
      await tester.pumpWidget(
        _wrap(
          ProfileScreen(
            darkTheme: false,
            reduceMotion: false,
            masteredCount: 4,
            bookmarkedTopicCount: 0,
            bookmarkedTermCount: 0,
            dailyGoal: 5,
            dailyStudiedCount: 2,
            onSetDailyGoal: (_) {},
            onToggleDarkTheme: (_) {},
            onToggleReduceMotion: (_) {},
            onOpenHotspots: () {},
            onOpenCatalog: () {},
            onResetProgress: () {},
          ),
        ),
      );
      expect(find.text('2 / 5 节点'), findsOneWidget);
      expect(find.text('4 / 5 节点'), findsNothing);
    });

    testWidgets('TextInputDialog 关闭动画期间控制器保持有效', (tester) async {
      String? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (ctx) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await showDialog<String>(
                      context: ctx,
                      builder: (_) => const TextInputDialog(
                        title: '输入',
                        hintText: 'hint',
                        confirmLabel: '保存',
                      ),
                    );
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  内容  ');
      await tester.tap(find.text('保存'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(result, '内容');
    });
  });
}
