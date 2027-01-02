import 'dart:convert';
import 'package:crypto/crypto.dart' as crypto;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:inkweave_codetree/data/local_store.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkweave_codetree/data/ai_chat_service.dart';
import 'package:inkweave_codetree/data/github_easy_code_repo.dart';
import 'package:inkweave_codetree/data/pack_catalog_service.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/screens/ai_screen.dart';
import 'package:inkweave_codetree/screens/dict_screen.dart';
import 'package:inkweave_codetree/screens/learn_screen.dart';
import 'package:inkweave_codetree/screens/terminal_screen.dart';
import 'package:inkweave_codetree/theme/ink_weave_theme.dart';

void main() {
  group('GitHubEasyCodeRepo', () {
    test('normalizes quoted and weak ETags', () {
      expect(GitHubEasyCodeRepo.normalizeEtag('W/"abc123"'), 'abc123');
      expect(GitHubEasyCodeRepo.normalizeEtag('"xyz"'), 'xyz');
      expect(GitHubEasyCodeRepo.normalizeEtag('  plain  '), 'plain');
      expect(GitHubEasyCodeRepo.normalizeEtag(null), '');
    });

    test('validates safe HTTPS URLs only', () {
      expect(
        GitHubEasyCodeRepo.isSafeHttpsUrl(
          'https://raw.githubusercontent.com/zukushig/easy-code/main/content/catalog-index.json',
        ),
        isTrue,
      );
      expect(GitHubEasyCodeRepo.isSafeHttpsUrl('http://example.com'), isFalse);
      expect(
        GitHubEasyCodeRepo.isSafeHttpsUrl('https://user@evil.example/x'),
        isFalse,
      );
    });
  });

  group('Models', () {
    test('localizes difficulty labels', () {
      const topic = TopicItem(
        id: 't1',
        titleZh: '变量',
        summaryZh: '摘要',
        difficulty: 'beginner',
      );
      expect(topic.difficultyLabel, '入门');
    });

    test('parses TechHotspotItem and PackCatalogEntry from JSON', () {
      final hotspot = TechHotspotItem.fromJson({
        'id': 'h1',
        'title': '测试热点',
        'source': 'Blog',
        'category': 'ai',
        'publishedAt': '2026-12-27T00:00:00Z',
        'url': 'https://example.com',
        'summary': '摘要',
        'tags': ['flutter'],
        'matchedPackIds': ['core.seed'],
      });
      expect(hotspot.category, 'ai');
      expect(hotspot.matchedPackIds, ['core.seed']);

      final entry = PackCatalogEntry.fromJson({
        'packId': 'core.seed',
        'title': {'zh-CN': '编程思维基石'},
        'counts': {'topics': 6, 'terms': 6, 'examples': 12},
      });
      expect(entry.titleZh, '编程思维基石');
      expect(entry.exampleCount, 12);
    });
  });

  group('PackCatalogService', () {
    test('fetches catalog index and skips empty packId entries', () async {
      final client = MockClient((req) async {
        expect(req.url.toString(), GitHubEasyCodeRepo.catalogIndexUrl);
        return http.Response(
          jsonEncode({
            'packs': [
              {
                'packId': 'python.basics',
                'title': {'zh-CN': 'Python 入门'},
                'path': 'content/packs/python.basics',
                'counts': {'topics': 2, 'terms': 1, 'examples': 1},
              },
              {
                'packId': '',
                'title': {'zh-CN': '无效包'},
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final packs = await PackCatalogService.fetchCatalog(client: client);
      expect(packs.length, 1);
      expect(packs.first.packId, 'python.basics');
      expect(packs.first.titleZh, 'Python 入门');
      expect(packs.first.category, 'python');
    });

    test('downloads LoadedPackBundle and parses UTF-8 content', () async {
      final topicsBody = jsonEncode([
        {
          'id': 'py.var',
          'title': {'zh-CN': '变量与类型'},
          'summary': {'zh-CN': '理解动态类型绑定'},
          'difficulty': 'beginner',
        },
      ]);
      final termsBody = jsonEncode([
        {
          'id': 'term.dict',
          'name': {'zh-CN': '字典'},
          'definition': {'zh-CN': '键值对映射结构'},
          'aliases': ['dict', 'map'],
        },
      ]);
      final examplesBody = jsonEncode([
        {
          'id': 'ex.hello',
          'title': {'zh-CN': '打印示例'},
          'explanation': {'zh-CN': '基础标准输出'},
          'code': 'print(42)',
          'expectedOutput': '42',
        },
      ]);
      String sha(String value) =>
          crypto.sha256.convert(utf8.encode(value)).toString();
      final manifestBody = jsonEncode({
        'files': [
          {
            'path': 'content/topics.json',
            'sha256': sha(topicsBody),
            'sizeBytes': utf8.encode(topicsBody).length,
          },
          {
            'path': 'content/terms.json',
            'sha256': sha(termsBody),
            'sizeBytes': utf8.encode(termsBody).length,
          },
          {
            'path': 'content/examples.json',
            'sha256': sha(examplesBody),
            'sizeBytes': utf8.encode(examplesBody).length,
          },
        ],
      });
      final client = MockClient((req) async {
        final url = req.url.toString();
        if (url.endsWith('/manifest.json')) {
          return http.Response.bytes(utf8.encode(manifestBody), 200);
        }
        if (url.endsWith('/topics.json')) {
          return http.Response.bytes(utf8.encode(topicsBody), 200);
        }
        if (url.endsWith('/terms.json')) {
          return http.Response.bytes(utf8.encode(termsBody), 200);
        }
        if (url.endsWith('/examples.json')) {
          return http.Response.bytes(utf8.encode(examplesBody), 200);
        }
        return http.Response('not found', 404);
      });

      const entry = PackCatalogEntry(
        packId: 'python.basics',
        titleZh: 'Python 入门',
        category: 'python',
        path: 'content/packs/python.basics',
        topicCount: 1,
        termCount: 1,
        exampleCount: 1,
      );

      final bundle = await PackCatalogService.downloadPack(
        entry,
        client: client,
      );
      expect(bundle.packId, 'python.basics');
      expect(bundle.titleZh, 'Python 入门');
      expect(bundle.topics.single.titleZh, '变量与类型');
      expect(bundle.terms.single.displayName, '字典');
      expect(bundle.terms.single.aliases, ['dict', 'map']);
      expect(bundle.examples.single.expectedOutput, '42');
    });

    test('round-trips LoadedPackBundle toJson and fromJson', () {
      const original = LoadedPackBundle(
        packId: 'core.seed',
        titleZh: '编程思维基石',
        topics: [
          TopicItem(
            id: 't1',
            titleZh: '变量',
            summaryZh: '绑定名称与值',
            difficulty: 'beginner',
          ),
        ],
        terms: [
          TermItem(
            id: 'tm1',
            displayName: '作用域',
            definitionZh: '名称可见范围',
            aliases: ['scope'],
          ),
        ],
        examples: [
          CodeExample(
            id: 'ex1',
            titleZh: '打印',
            explanationZh: '输出 hello',
            code: 'print("hello")',
            expectedOutput: 'hello',
          ),
        ],
      );
      final restored = LoadedPackBundle.fromJson(original.toJson());
      expect(restored.packId, original.packId);
      expect(restored.titleZh, original.titleZh);
      expect(restored.topics.single.titleZh, '变量');
      expect(restored.terms.single.aliases, ['scope']);
      expect(restored.examples.single.expectedOutput, 'hello');
    });

    test('rejects unsafe path traversal in pack entry', () async {
      const badEntry = PackCatalogEntry(
        packId: 'evil',
        titleZh: '恶意路径',
        category: 'bad',
        path: '../secrets',
        topicCount: 0,
        termCount: 0,
        exampleCount: 0,
      );

      expect(
        () => PackCatalogService.downloadPack(badEntry),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  group('Pack switching widgets', () {
    Widget wrap(Widget child) => MaterialApp(
          theme: InkWeaveTheme.light(),
          home: Scaffold(body: child),
        );

    const topicsA = [
      TopicItem(
        id: 'a1',
        titleZh: '旧包节点',
        summaryZh: '旧摘要',
        difficulty: 'beginner',
      ),
    ];
    const topicsB = [
      TopicItem(
        id: 'b1',
        titleZh: '新包节点',
        summaryZh: '新摘要',
        difficulty: 'intermediate',
      ),
    ];

    testWidgets('LearnScreen renders live pack title, cloud view and topics',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          LearnScreen(
            topics: topicsB,
            activePackTitle: '网络协议进阶',
            masteredIds: const {},
            bookmarkedIds: const {},
            dailyGoal: 5,
            onToggleMastered: (_) {},
            onToggleBookmark: (_) {},
            onOpenHotspots: () {},
            onOpenCatalog: () {},
            onShowToast: (_) {},
          ),
        ),
      );
      expect(find.text('网络协议进阶 · 已掌握 0/1'), findsOneWidget);
      expect(find.text('知识云图'), findsOneWidget);
      expect(find.text('学习节律'), findsOneWidget);
      expect(find.text('换包'), findsOneWidget);
      expect(find.text('新包节点'), findsWidgets);

      await tester.tap(find.text('知识云图'));
      await tester.pumpAndSettle();
      expect(find.text('知识云图 · 依赖路径'), findsWidgets);
    });

    testWidgets('DictScreen displays terms from active pack', (tester) async {
      await tester.pumpWidget(
        wrap(
          DictScreen(
            terms: const [
              TermItem(
                id: 'tm1',
                displayName: '握手协议',
                definitionZh: '建立连接前的三次确认',
                aliases: ['handshake'],
              ),
            ],
            activePackTitle: '网络协议进阶',
            bookmarkedTermIds: const {},
            onToggleBookmark: (_) {},
            onShowToast: (_) {},
          ),
        ),
      );
      expect(find.text('握手协议'), findsOneWidget);
      expect(find.text('建立连接前的三次确认'), findsOneWidget);
    });

    testWidgets('TerminalScreen resets mounted pack hint on pack switch',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          TerminalScreen(
            activePackId: 'pack.alpha',
            examples: const [
              CodeExample(
                id: 'ex1',
                titleZh: '示例A',
                explanationZh: '说明A',
                code: 'print(1)',
                expectedOutput: '1',
              ),
            ],
            onShowToast: (_) {},
          ),
        ),
      );
      expect(find.textContaining('pack.alpha'), findsWidgets);

      await tester.pumpWidget(
        wrap(
          TerminalScreen(
            activePackId: 'pack.beta',
            examples: const [
              CodeExample(
                id: 'ex2',
                titleZh: '示例B',
                explanationZh: '说明B',
                code: 'print(2)',
                expectedOutput: '2',
              ),
            ],
            onShowToast: (_) {},
          ),
        ),
      );
      final shellToggle = find.text('命令行练习');
      if (shellToggle.evaluate().isNotEmpty) {
        await tester.tap(shellToggle);
        await tester.pumpAndSettle();
      }
      expect(find.textContaining('pack.beta'), findsWidgets);
      expect(find.textContaining('已挂载知识包：pack.beta'), findsOneWidget);
    });

    testWidgets('AiScreen resets selected context IDs when topics change',
        (tester) async {
      await tester.pumpWidget(
        wrap(AiScreen(topics: topicsA, onShowToast: (_) {})),
      );
      expect(find.text('参考节点 · 1'), findsOneWidget);
      expect(find.text('旧包节点'), findsWidgets);

      await tester.pumpWidget(
        wrap(AiScreen(topics: topicsB, onShowToast: (_) {})),
      );
      expect(find.text('参考节点 · 1'), findsOneWidget);
      expect(find.text('新包节点'), findsWidgets);
      expect(find.text('旧包节点'), findsNothing);
    });
  });

  group('AiChatService & PackEdge', () {
    test('normalizes OpenAI-compatible endpoint URL', () {
      expect(
        AiChatService.buildEndpointUrl('https://api.openai.com'),
        'https://api.openai.com/v1/chat/completions',
      );
      expect(
        AiChatService.buildEndpointUrl('https://example.com/v1/'),
        'https://example.com/v1/chat/completions',
      );
    });

    test('calls configured endpoint and parses reply', () async {
      final client = MockClient((req) async {
        expect(
            req.url.toString(), 'https://api.example.com/v1/chat/completions');
        expect(req.headers['Authorization'], 'Bearer sk-test');
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': '这是在线回复'},
                },
              ],
            }),
          ),
          200,
        );
      });
      final reply = await AiChatService.ask(
        question: '解释闭包',
        selectedTopics: const [],
        config: const AiEndpointConfig(
          baseUrl: 'https://api.example.com',
          model: 'test-model',
          apiKey: 'sk-test',
        ),
        client: client,
      );
      expect(reply.isLive, isTrue);
      expect(reply.content, '这是在线回复');
    });

    test('parses real core.seed localizedDefinitions in terms', () {
      final parsed = PackCatalogService.parseTerms([
        {
          'id': 'term.var',
          'displayName': '变量',
          'localizedDefinitions': {'zh-CN': '绑定名称与值的引用', 'en': 'Named binding'},
          'aliases': ['variable'],
        },
      ]);
      expect(parsed.single.displayName, '变量');
      expect(parsed.single.definitionZh, '绑定名称与值的引用');
      expect(parsed.single.aliases, ['variable']);
    });

    test('round-trips PackEdge in LoadedPackBundle', () {
      const bundle = LoadedPackBundle(
        packId: 'p1',
        titleZh: '包1',
        topics: [],
        terms: [],
        examples: [],
        edges: [PackEdge(from: 't1', to: 't2', relation: 'prereq')],
      );
      final restored = LoadedPackBundle.fromJson(bundle.toJson());
      expect(restored.edges.single.from, 't1');
      expect(restored.edges.single.to, 't2');
      expect(restored.edges.single.relation, 'prereq');
    });

    test('rejects malformed or userinfo https urls', () {
      expect(
          GitHubEasyCodeRepo.isSafeHttpsUrl(
              'https://github.com/zukushig/easy-code'),
          isTrue);
      expect(GitHubEasyCodeRepo.isSafeHttpsUrl('https://?evil=1'), isFalse);
      expect(GitHubEasyCodeRepo.isSafeHttpsUrl('https://user:pass@example.com'),
          isFalse);
      expect(GitHubEasyCodeRepo.isSafeHttpsUrl('http://example.com'), isFalse);
    });

    test('exports and imports LocalStore backup without leaking API key',
        () async {
      SharedPreferences.setMockInitialValues({});
      final store = await LocalStore.open();
      await store.setDarkTheme(true);
      await store.setDailyGoal(8);
      await store.setMasteredIds({'t1', 't2'});
      await store.setTopicNotes({'t1': '复习闭包'});
      await store.setAiApiKey('sk-secret-do-not-export');
      await store.setHotspotsEtag('abc');
      await store.setCachedHotspotsJson('{"items":[]}');

      final backup = store.exportBackupJson();
      expect(backup.contains('sk-secret-do-not-export'), isFalse);

      await store.clearContentCaches();
      expect(store.hotspotsEtag, isEmpty);
      expect(store.cachedHotspotsJson, isNull);
      expect(store.topicNotes['t1'], '复习闭包');

      await store.setMasteredIds({});
      await store.setTopicNotes({});
      final ok = await store.importBackupJson(backup);
      expect(ok, isTrue);
      expect(store.darkTheme, isTrue);
      expect(store.dailyGoal, 8);
      expect(store.masteredIds, {'t1', 't2'});
      expect(store.topicNotes['t1'], '复习闭包');
      expect(store.aiApiKey, 'sk-secret-do-not-export');
    });
  });
}
