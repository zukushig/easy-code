import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:inkweave_codetree/data/ai_chat_service.dart';
import 'package:inkweave_codetree/data/code_workbench_engine.dart';
import 'package:inkweave_codetree/data/local_store.dart';
import 'package:inkweave_codetree/data/pack_catalog_service.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/models/lesson_v2_models.dart';
import 'package:inkweave_codetree/screens/ai_screen.dart';
import 'package:inkweave_codetree/screens/dict_screen.dart';
import 'package:inkweave_codetree/screens/learn_screen.dart';
import 'package:inkweave_codetree/screens/lesson_player_screen.dart';
import 'package:inkweave_codetree/screens/tech_hotspots_screen.dart';
import 'package:inkweave_codetree/theme/ink_weave_theme.dart';
import 'package:inkweave_codetree/theme/ink_weave_tokens.dart';
import 'package:inkweave_codetree/widgets/floating_tab_bar.dart';
import 'package:inkweave_codetree/main.dart';

void main() {
  Widget wrap(Widget child, {Size? size, double textScale = 1.0}) {
    final content = Scaffold(body: child);
    return MaterialApp(
      theme: InkWeaveTheme.light(),
      home: size == null && textScale == 1.0
          ? content
          : MediaQuery(
              data: MediaQueryData(
                size: size ?? const Size(400, 800),
                textScaler: TextScaler.linear(textScale),
              ),
              child: content,
            ),
    );
  }

  group('TermItem extended schema parsing', () {
    test('parses and round-trips full terms.json metadata', () {
      final parsed = PackCatalogService.parseTerms([
        {
          'id': 'term.variable',
          'termType': 'concept',
          'displayName': 'variable',
          'aliases': [
            {'text': '变量', 'locale': 'zh-CN', 'matchType': 'alias'},
            {'text': 'var', 'locale': 'en', 'matchType': 'abbreviation'},
          ],
          'localizedDefinitions': {
            'zh-CN': '与数据绑定的名字。',
            'en': 'A name bound to a value.',
          },
          'exampleIds': ['ex.variables.demo'],
          'relatedTermIds': ['term.val-var'],
          'topicIds': ['basics.variables'],
          'reviewStatus': 'aiDraft',
        },
      ]);
      final term = parsed.single;
      expect(term.termType, 'concept');
      expect(term.termTypeLabel, '概念');
      expect(term.localizedName, '变量');
      expect(term.definitionEn, 'A name bound to a value.');
      expect(term.exampleIds, ['ex.variables.demo']);
      expect(term.relatedTermIds, ['term.val-var']);
      expect(term.topicIds, ['basics.variables']);
      expect(term.reviewStatus, 'aiDraft');

      final bundle = LoadedPackBundle(
        packId: 'core.seed',
        titleZh: '种子包',
        topics: const [],
        terms: parsed,
        examples: const [],
      );
      final restored = LoadedPackBundle.fromJson(bundle.toJson()).terms.single;
      expect(restored.termType, 'concept');
      expect(restored.definitionEn, 'A name bound to a value.');
      expect(restored.exampleIds, ['ex.variables.demo']);
      expect(restored.reviewStatus, 'aiDraft');
    });
  });

  group('AiChatService SSE streaming & connection test', () {
    test('parseSseContentDelta extracts content and ignores control lines', () {
      expect(
        AiChatService.parseSseContentDelta(
          '{"choices":[{"delta":{"content":"你好"}}]}',
        ),
        '你好',
      );
      expect(AiChatService.parseSseContentDelta('[DONE]'), isNull);
      expect(AiChatService.parseSseContentDelta('{bad json'), isNull);
      expect(AiChatService.parseSseContentDelta('{"choices":[]}'), isNull);
    });

    test('streamAsk yields progressive SSE chunks', () async {
      final client = MockClient.streaming((req, bodyStream) async {
        expect(req.headers['Authorization'], 'Bearer sk-stream');
        final controller = StreamController<List<int>>();
        scheduleMicrotask(() {
          controller.add(utf8.encode(
            'data: {"choices":[{"delta":{"content":"第一段"}}]}\n\n',
          ));
          controller.add(utf8.encode(
            'data: {"choices":[{"delta":{"content":" + 第二段"}}]}\n\n',
          ));
          controller.add(utf8.encode('data: [DONE]\n\n'));
          controller.close();
        });
        return http.StreamedResponse(
          controller.stream,
          200,
          headers: {'content-type': 'text/event-stream; charset=utf-8'},
        );
      });

      final chunks = await AiChatService.streamAsk(
        question: '解释变量',
        selectedTopics: const [],
        config: const AiEndpointConfig(
          baseUrl: 'https://api.example.com/v1',
          model: 'test-model',
          apiKey: 'sk-stream',
        ),
        client: client,
      ).toList();

      expect(chunks.length, 2);
      expect(chunks.first.content, '第一段');
      expect(chunks.last.content, '第一段 + 第二段');
      expect(chunks.last.isLive, isTrue);
    });

    test('streamAsk falls back cleanly to non-SSE JSON response', () async {
      final client = MockClient.streaming((req, bodyStream) async {
        final payload = utf8.encode(jsonEncode({
          'choices': [
            {
              'message': {'content': '一次性 JSON 回复'},
            },
          ],
        }));
        return http.StreamedResponse(
          Stream.value(payload),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final chunks = await AiChatService.streamAsk(
        question: '你好',
        selectedTopics: const [],
        config: const AiEndpointConfig(
          baseUrl: 'https://api.example.com',
          model: 'test-model',
          apiKey: 'sk-json',
        ),
        client: client,
      ).toList();

      expect(chunks.single.isLive, isTrue);
      expect(chunks.single.content, '一次性 JSON 回复');
    });

    test('testConnection reports success and HTTP auth failure', () async {
      final okClient = MockClient(
        (_) async => http.Response('{"choices":[]}', 200),
      );
      final okRes = await AiChatService.testConnection(
        const AiEndpointConfig(
          baseUrl: 'https://api.example.com/v1',
          apiKey: 'sk-ok',
        ),
        client: okClient,
      );
      expect(okRes.ok, isTrue);
      expect(okRes.message, contains('连接成功'));

      final badClient = MockClient((_) async => http.Response('no', 401));
      final badRes = await AiChatService.testConnection(
        const AiEndpointConfig(
          baseUrl: 'https://api.example.com/v1',
          apiKey: 'sk-bad',
        ),
        client: badClient,
      );
      expect(badRes.ok, isFalse);
      expect(badRes.message, contains('401'));
    });
  });

  group('DictScreen bilingual detail & filtering', () {
    testWidgets('opens term detail sheet with EN toggle and draft notice',
        (tester) async {
      TermItem? asked;
      await tester.pumpWidget(
        wrap(
          DictScreen(
            terms: const [
              TermItem(
                id: 'term.var',
                displayName: 'variable',
                definitionZh: '与数据绑定的名字。',
                definitionEn: 'A name bound to a value.',
                termType: 'concept',
                aliases: ['变量', 'var'],
                aliasEntries: [
                  TermAlias(text: '变量', locale: 'zh-CN', matchType: 'alias'),
                ],
                reviewStatus: 'aiDraft',
              ),
              TermItem(
                id: 'term.for',
                displayName: 'for loop',
                definitionZh: '遍历序列的循环语句。',
                termType: 'syntax',
              ),
            ],
            bookmarkedTermIds: const {},
            onToggleBookmark: (_) {},
            onAskAiAboutTerm: (t) => asked = t,
            onShowToast: (_) {},
          ),
        ),
      );

      expect(find.text('概念'), findsWidgets);
      expect(find.text('语法'), findsWidgets);
      expect(find.text('变量'), findsOneWidget);
      expect(find.text('variable'), findsOneWidget);

      await tester.tap(find.text('变量'));
      await tester.pumpAndSettle();

      expect(find.text('A name bound to a value.'), findsOneWidget);
      expect(find.text('注：此词条为草稿内容，待人工复核。'), findsOneWidget);

      await tester.tap(find.text('EN'));
      await tester.pumpAndSettle();
      expect(find.text('A name bound to a value.'), findsOneWidget);

      await tester.ensureVisible(find.text('让 AI 用例子讲透这个术语'));
      await tester.tap(find.text('让 AI 用例子讲透这个术语'));
      await tester.pumpAndSettle();
      expect(asked?.id, 'term.var');
    });
  });

  group('LearnScreen, LessonPlayerScreen, Hotspots, AiScreen & TabBar v2.5',
      () {
    testWidgets('LearnScreen removes kaomoji and enforces 48dp FSRS buttons',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          LearnScreen(
            topics: const [
              TopicItem(
                id: 't1',
                titleZh: '变量绑定',
                summaryZh: '名称指向对象',
                difficulty: 'beginner',
              ),
            ],
            masteredIds: const {},
            bookmarkedIds: const {},
            dailyGoal: 5,
            onToggleMastered: (_) {},
            onToggleBookmark: (_) {},
            onOpenHotspots: () {},
            onOpenCatalog: () {},
            onRateReview: (_, __) {},
            onShowToast: (_) {},
          ),
        ),
      );

      expect(find.text('(•‿•)'), findsNothing);
      final verticalScroll = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axis == Axis.vertical,
      );
      final cardFinder = find.byKey(const ValueKey('topic-card-t1'));
      for (var i = 0; i < 8 && cardFinder.evaluate().isEmpty; i++) {
        await tester.drag(verticalScroll, const Offset(0, -260));
        await tester.pumpAndSettle();
      }
      expect(cardFinder, findsOneWidget);
      await tester.ensureVisible(cardFinder);
      await tester.pumpAndSettle();
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();
      expect(find.text('自测回忆 · 变量绑定'), findsOneWidget);

      final goodLabel = find.textContaining('良好 · ');
      await tester.scrollUntilVisible(
        goodLabel,
        120,
        scrollable: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axis == Axis.vertical,
        ),
      );
      await tester.pumpAndSettle();
      final goodBtn = find.ancestor(
        of: goodLabel,
        matching: find.byType(OutlinedButton),
      );
      expect(goodBtn, findsOneWidget);
      expect(tester.getSize(goodBtn).height, greaterThanOrEqualTo(48.0));
    });

    testWidgets('LessonPlayerScreen shows semantic icon feedback without emoji',
        (tester) async {
      const lesson = LessonV2(
        id: 'basics.var',
        title: '变量微课',
        difficulty: 'beginner',
        prereq: [],
        terms: ['变量'],
        hook: '把名字贴在盒子上。',
        predict: PredictQuestion(
          language: 'python',
          code: 'x = 1\nprint(x)',
          options: [
            PredictOption(label: '1', isCorrect: true, feedback: '正确输出 1'),
            PredictOption(label: 'x', isCorrect: false, feedback: '不带引号'),
          ],
        ),
        pitfall: '不要把赋值当成相等比较。',
        drill: DrillTask(
          prompt: '打印 2',
          starterCode: 'print(1)',
          expectedOutput: '2',
          hints: ['把 1 改成 2'],
        ),
        review: LessonReview(question: '变量是什么？', answer: '绑定值的名称'),
      );

      await tester.pumpWidget(
        wrap(
          LessonPlayerScreen(
            lesson: lesson,
            onRateReview: (_, __) {},
          ),
        ),
      );

      await tester.tap(find.text('猜输出'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('1'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);
      expect(find.textContaining('✅'), findsNothing);
    });

    testWidgets('TechHotspotsScreen humanizes sync mode and opens reader sheet',
        (tester) async {
      TechHotspotItem? askedItem;
      await tester.pumpWidget(
        wrap(
          TechHotspotsScreen(
            onAskAiAboutHotspot: (item) => askedItem = item,
          ),
        ),
      );

      expect(find.textContaining('offline-curated'), findsNothing);
      expect(find.textContaining('离线精选'), findsOneWidget);

      await tester.tap(find.textContaining('Android 15+ 16KB'));
      await tester.pumpAndSettle();
      expect(find.text('让 AI 用白话拆解这篇热点'), findsOneWidget);
      await tester.tap(find.text('让 AI 用白话拆解这篇热点'));
      await tester.pumpAndSettle();
      expect(askedItem?.id, 'hotspot-android-16kb-page-size');
    });

    testWidgets('AiScreen keeps multi-turn history and fits 360dp at 1.6x',
        (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        wrap(
          AiScreen(
            topics: const [
              TopicItem(
                id: 't1',
                titleZh: '变量',
                summaryZh: '绑定名称与对象',
                difficulty: 'beginner',
              ),
            ],
            onShowToast: (_) {},
          ),
          size: const Size(360, 800),
          textScale: 1.6,
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('用生活例子讲一遍'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('考我一道小陷阱题'));
      await tester.pumpAndSettle();

      // Multi-turn keeps both user questions visible in history
      expect(find.text('用生活例子讲一遍'), findsWidgets);
      expect(find.text('考我一道小陷阱题'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('FloatingTabBar animates sliding indicator across tab changes',
        (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: InkWeaveTheme.dark(),
          home: StatefulBuilder(
            builder: (ctx, setState) => Scaffold(
              bottomNavigationBar: FloatingTabBar(
                selectedIndex: selected,
                onSelect: (i) => setState(() => selected = i),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('AI'));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(find.bySemanticsLabel('词典'));
      await tester.pumpAndSettle();
      expect(selected, 1);
      expect(tester.takeException(), isNull);
    });
  });
  group('release review regression (v2.5.0 verification)', () {
    test('SSE parser handles chunk-split UTF-8 bytes and partial lines',
        () async {
      final full = 'data: {"choices":[{"delta":{"content":"中文流式"}}]}\n\n'
          'data: [DONE]\n\n';
      final bytes = utf8.encode(full);
      final client = MockClient.streaming((req, bodyStream) async {
        final controller = StreamController<List<int>>();
        scheduleMicrotask(() {
          for (var i = 0; i < bytes.length; i += 7) {
            final end = (i + 7) < bytes.length ? i + 7 : bytes.length;
            controller.add(bytes.sublist(i, end));
          }
          controller.close();
        });
        return http.StreamedResponse(
          controller.stream,
          200,
          headers: {'content-type': 'text/event-stream; charset=utf-8'},
        );
      });
      final chunks = await AiChatService.streamAsk(
        question: '测试拆包',
        selectedTopics: const [],
        config: const AiEndpointConfig(
          baseUrl: 'https://api.example.com/v1',
          model: 'm',
          apiKey: 'k',
        ),
        client: client,
      ).toList();
      expect(chunks.last.content, '中文流式');
      expect(chunks.last.isLive, isTrue);
    });

    test('free mode workbench snippet does not fail on non-empty stdout', () {
      final d = CodeWorkbenchEngine.diagnoseLocally(
        code: 'print("hello")',
        runResult: const WorkbenchRunResult(
          stdout: 'hello\n',
          stderr: '',
          exitCode: 0,
          elapsedMs: 1,
        ),
        referenceExample: const CodeExample(
          id: 'ai.snippet',
          titleZh: 'AI 代码片段',
          explanationZh: '',
          code: 'print("hello")',
          expectedOutput: '',
          isDrill: true,
        ),
        validationMode: 'free',
      );
      expect(d.summary, contains('自由预览模式'));
      expect(d.summary, isNot(contains('存在差异')));
    });

    testWidgets(
        'stopping an in-flight AI stream resets sending and allows retry',
        (tester) async {
      var calls = 0;
      final firstController = StreamController<List<int>>(sync: true);
      http.Client clientFactory() {
        return MockClient.streaming((req, bodyStream) async {
          final idx = calls++;
          if (idx == 0) {
            return http.StreamedResponse(
              firstController.stream,
              200,
              headers: {'content-type': 'text/event-stream; charset=utf-8'},
            );
          }
          return http.StreamedResponse(
            Stream.fromIterable(<List<int>>[
              utf8.encode(
                  'data: {"choices":[{"delta":{"content":"第二次成功"}}]}\n\n'),
              utf8.encode('data: [DONE]\n\n'),
            ]),
            200,
            headers: {'content-type': 'text/event-stream; charset=utf-8'},
          );
        });
      }

      await tester.pumpWidget(
        MaterialApp(
          theme: InkWeaveTheme.light(),
          home: Scaffold(
            body: AiScreen(
              aiConfig: const AiEndpointConfig(
                baseUrl: 'https://api.example.com/v1',
                model: 'm',
                apiKey: 'k',
              ),
              httpClientFactory: clientFactory,
              onShowToast: (_) {},
            ),
          ),
        ),
      );
      await tester.runAsync(() async {
        await tester.enterText(find.byType(TextField).last, '第一个问题');
        await tester.pump();
        await tester.tap(find.text('发送'));
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump();
      expect(find.text('停止'), findsOneWidget);

      firstController.add(utf8.encode(
        'data: {"choices":[{"delta":{"content":"半截回复"}}]}\n\n',
      ));
      await tester.pump();
      expect(find.textContaining('半截回复'), findsWidgets);

      await tester.tap(find.text('停止'));
      await tester.pump();
      expect(find.text('停止'), findsNothing);
      expect(find.text('发送'), findsOneWidget);
      expect(find.text('已停止生成'), findsOneWidget);

      await tester.runAsync(() async {
        await tester.enterText(find.byType(TextField).last, '第二个问题');
        await tester.pump();
        await tester.tap(find.text('发送'));
        await Future<void>.delayed(const Duration(milliseconds: 80));
      });
      await tester.pumpAndSettle();
      expect(find.textContaining('第二次成功', findRichText: true), findsWidgets);
      expect(find.text('发送'), findsOneWidget);
      await tester.runAsync(() async {
        await firstController.close();
        await Future<void>.delayed(Duration.zero);
      });
    });

    testWidgets('switching pack while streaming clears sending state',
        (tester) async {
      final controller = StreamController<List<int>>(sync: true);
      addTearDown(controller.close);
      http.Client clientFactory() =>
          MockClient.streaming((req, bodyStream) async {
            scheduleMicrotask(() {
              controller.add(utf8.encode(
                'data: {"choices":[{"delta":{"content":"流"}}]}\n\n',
              ));
            });
            return http.StreamedResponse(
              controller.stream,
              200,
              headers: {'content-type': 'text/event-stream; charset=utf-8'},
            );
          });
      const topicsA = [
        TopicItem(
            id: 'a1', titleZh: 'A', summaryZh: 'sa', difficulty: 'beginner'),
      ];
      const topicsB = [
        TopicItem(
            id: 'b1', titleZh: 'B', summaryZh: 'sb', difficulty: 'beginner'),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: InkWeaveTheme.light(),
          home: Scaffold(
            body: AiScreen(
              topics: topicsA,
              aiConfig: const AiEndpointConfig(
                baseUrl: 'https://api.example.com/v1',
                model: 'm',
                apiKey: 'k',
              ),
              httpClientFactory: clientFactory,
              onShowToast: (_) {},
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField).last, '问');
      await tester.pump();
      await tester.tap(find.text('发送'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.text('停止'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: InkWeaveTheme.light(),
          home: Scaffold(
            body: AiScreen(
              topics: topicsB,
              aiConfig: const AiEndpointConfig(
                baseUrl: 'https://api.example.com/v1',
                model: 'm',
                apiKey: 'k',
              ),
              httpClientFactory: clientFactory,
              onShowToast: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('停止'), findsNothing);
      expect(find.text('发送'), findsOneWidget);
    });

    testWidgets(
        'end-to-end dictionary sheet to workbench closes modal & switches tab',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final store = await LocalStore.open();
      await tester.pumpWidget(InkWeaveApp(store: store));
      await tester.pumpAndSettle();

      await tester.tap(find.text('词典').last);
      await tester.pumpAndSettle();

      // 点击第一条术语打开详情抽屉
      final dictScreen = tester.widget<DictScreen>(find.byType(DictScreen));
      final firstName = (dictScreen.terms ?? const <TermItem>[]).isNotEmpty
          ? dictScreen.terms!.first.localizedName
          : '';
      expect(firstName, isNotEmpty);
      await tester.tap(find.text(firstName).first);
      await tester.pumpAndSettle();

      // 测试环境未配置 AI 模型，按钮文案为「尚未连接模型 · 点此前往 AI 页配置」（v3.12.0 起统一口径）
      await tester.ensureVisible(find.text('尚未连接模型 · 点此前往 AI 页配置'));
      await tester.tap(find.text('尚未连接模型 · 点此前往 AI 页配置'));
      await tester.pumpAndSettle();

      expect(find.text('尚未连接模型 · 点此前往 AI 页配置'), findsNothing);
      expect(find.text('AI 助手'), findsOneWidget);
    });

    test('tokens.json syncs tag/rim/motion tokens with Dart constants',
        () async {
      final raw = await rootBundle.loadString('assets/tokens/tokens.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      expect(
        (json['meta'] as Map)['documentVersion'],
        InkWeaveTokens.documentVersion,
      );
      expect(InkWeaveTokens.documentVersion, startsWith('v'));
      expect(InkWeaveTokens.radiusTag, 8.0);
      expect((json['radiusDp'] as Map)['tag'], 8);
      expect((json['motion'] as Map)['sheetMs'], 300);
      expect(InkWeaveTokens.sheetDuration.inMilliseconds, 300);
      // v3.11.2 起 standardMs 与 Dart 常量同步为 300（见 tokens.json / CHANGELOG 3.11.2）。
      expect((json['motion'] as Map)['standardMs'], 300);
      expect(InkWeaveTokens.standardDuration.inMilliseconds, 300);
      // v3.5 起纸墨色板换新：深色描边/高亮与 tokens.json 及 Dart 常量保持同步。
      expect((json['color']['dark'] as Map)['rimTop'], '#1FF2EDE3');
      expect((json['color']['dark'] as Map)['rimBottom'], '#08F2EDE3');
      expect((json['color']['light'] as Map)['searchHighlight'], '#242F5C78');
    });
  });
}
