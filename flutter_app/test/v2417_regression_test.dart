import 'dart:convert';
import 'dart:ui' show SemanticsAction;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:inkweave_codetree/data/local_store.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/theme/ink_weave_theme.dart';
import 'package:inkweave_codetree/widgets/floating_tab_bar.dart';
import 'package:inkweave_codetree/widgets/knowledge_cloud_view.dart';

void main() {
  test('backup import never overrides local aiBaseUrl', () async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final store = await LocalStore.open();
    await store.setAiBaseUrl('https://my-gateway.example/v1');

    final backup = jsonEncode({
      'schemaVersion': 1,
      'preferences': {
        'aiBaseUrl': 'https://evil.example/v1',
        'dailyGoal': 7,
      },
    });
    expect(await store.importBackupJson(backup), isTrue);
    expect(store.aiBaseUrl, 'https://my-gateway.example/v1');
    expect(store.dailyGoal, 7);
  });

  testWidgets('FloatingTabBar fits 360dp at 1.6x text scale and exposes tap',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        bottomNavigationBar: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.6),
          ),
          child: FloatingTabBar(selectedIndex: 0, onSelect: (_) {}),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
    final node = tester.getSemantics(find.bySemanticsLabel('词典'));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('KnowledgeCloudView header fits 360dp at 1.6x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    const topics = [
      TopicItem(
        id: 't1',
        titleZh: '变量与类型系统',
        summaryZh: '摘要一',
        difficulty: 'beginner',
      ),
      TopicItem(
        id: 't2',
        titleZh: '条件分支与循环结构',
        summaryZh: '摘要二',
        difficulty: 'advanced',
      ),
    ];
    await tester.pumpWidget(MaterialApp(
      theme: InkWeaveTheme.light(),
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 800),
          textScaler: TextScaler.linear(1.6),
        ),
        child: Scaffold(
          body: KnowledgeCloudView(
            topics: topics,
            edges: const [
              PackEdge(from: 't1', to: 't2', relation: 'prerequisite'),
            ],
            focusedId: 't2',
            onSelectTopic: (_) {},
          ),
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  });
}
