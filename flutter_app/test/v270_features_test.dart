import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:inkweave_codetree/data/local_store.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/widgets/knowledge_cloud_view.dart';

void main() {
  test('LocalStore exports and restores readHotspotIds cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    await store.setReadHotspotIds({'h1', 'h2'});
    final backup = store.exportBackupJson();
    final decoded = jsonDecode(backup) as Map<String, dynamic>;
    final state = decoded['state'] as Map<String, dynamic>;
    expect(state['readHotspotIds'], ['h1', 'h2']);

    await store.setReadHotspotIds({});
    expect(store.readHotspotIds, isEmpty);

    final ok = await store.importBackupJson(backup);
    expect(ok, isTrue);
    expect(store.readHotspotIds, {'h1', 'h2'});
  });

  testWidgets('KnowledgeCloudView shows quick action strip when callbacks set',
      (tester) async {
    TopicItem? openedLesson;
    TopicItem? searchedTerms;
    TopicItem? askedAi;

    const topics = [
      TopicItem(
        id: 't1',
        titleZh: '线段树',
        summaryZh: '区间查询与懒标记',
        difficulty: 'intermediate',
      ),
      TopicItem(
        id: 't2',
        titleZh: '树状数组',
        summaryZh: 'lowbit 前缀和',
        difficulty: 'intermediate',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KnowledgeCloudView(
            topics: topics,
            focusedId: 't1',
            onSelectTopic: (_) {},
            onOpenLesson: (t) => openedLesson = t,
            onSearchTerms: (t) => searchedTerms = t,
            onAskAi: (t) => askedAi = t,
          ),
        ),
      ),
    );

    expect(find.text('当前：线段树'), findsOneWidget);
    await tester.tap(find.text('进入微课'));
    await tester.tap(find.text('查关联词'));
    await tester.tap(find.text('问 AI'));
    expect(openedLesson?.id, 't1');
    expect(searchedTerms?.id, 't1');
    expect(askedAi?.id, 't1');
  });
}
