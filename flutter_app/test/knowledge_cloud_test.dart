import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/widgets/knowledge_cloud_view.dart';

void main() {
  testWidgets(
      'KnowledgeCloudView highlights prereq and next chips and handles taps',
      (tester) async {
    String? selected;
    const topics = [
      TopicItem(
          id: 't1', titleZh: '变量', summaryZh: 's1', difficulty: 'beginner'),
      TopicItem(
          id: 't2', titleZh: '函数', summaryZh: 's2', difficulty: 'beginner'),
      TopicItem(
          id: 't3', titleZh: '闭包', summaryZh: 's3', difficulty: 'intermediate'),
    ];
    const edges = [
      PackEdge(from: 't1', to: 't2', relation: 'prereq'),
      PackEdge(from: 't2', to: 't3', relation: 'next'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KnowledgeCloudView(
            topics: topics,
            edges: edges,
            focusedId: 't2',
            onSelectTopic: (id) => selected = id,
          ),
        ),
      ),
    );

    expect(find.text('前置 1 · 后续 1'), findsOneWidget);
    expect(find.text('前置 · 变量'), findsOneWidget);
    expect(find.text('后续 · 闭包'), findsOneWidget);

    await tester.tap(find.text('后续 · 闭包'));
    expect(selected, 't3');
  });
}
