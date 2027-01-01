import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inkweave_codetree/data/review_scheduler.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';
import 'package:inkweave_codetree/models/lesson_v2_models.dart';
import 'package:inkweave_codetree/screens/lesson_player_screen.dart';
import 'package:inkweave_codetree/widgets/knowledge_cloud_view.dart';

void main() {
  test('ReviewScheduler.previewIntervals formats Chinese labels for all grades',
      () {
    final now = DateTime.utc(2027, 1, 1);
    final previews = ReviewScheduler.previewIntervals(
      topicId: 't1',
      now: now,
    );
    expect(previews.length, 4);
    expect(previews[ReviewGrade.again], '6小时');
    expect(previews[ReviewGrade.hard], '1天');
    expect(previews[ReviewGrade.good], '2.5天');
    expect(previews[ReviewGrade.easy], '5天');
  });

  testWidgets('KnowledgeCloudView supports 2 rings (19 nodes) and +N overflow',
      (tester) async {
    final topics = [
      for (int i = 0; i < 22; i++)
        TopicItem(
          id: 't$i',
          titleZh: '节点$i',
          summaryZh: 's$i',
          difficulty: 'beginner',
        ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KnowledgeCloudView(
            topics: topics,
            focusedId: 't0',
            masteredIds: const {'t1'},
            dueIds: const {'t2'},
            onSelectTopic: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('+3'), findsOneWidget);
    expect(find.text('节点0'), findsOneWidget);
    expect(find.text('节点6'), findsOneWidget);
    expect(find.text('节点18'), findsOneWidget);
  });

  testWidgets('LessonPlayerScreen uses PageView and syncs step navigation',
      (tester) async {
    final lesson = LessonV2.fromJson({
      'schemaVersion': 2,
      'id': 'l1',
      'title': '测试微课',
      'difficulty': 'beginner',
      'prereq': [],
      'terms': [],
      'hook': '引入内容',
      'predict': {
        'language': 'python',
        'code': 'print(1)',
        'options': [
          {'label': '1', 'isCorrect': true, 'feedback': '正确'},
          {'label': '2', 'isCorrect': false, 'feedback': '错误'},
        ],
      },
      'pitfall': '常见陷阱说明',
      'drill': {
        'prompt': '练习题',
        'language': 'python',
        'starterCode': 'print(0)',
        'expectedOutput': '1',
        'hints': ['打印 1'],
      },
      'review': {'question': 'Q?', 'answer': 'A.'},
    });

    await tester.pumpWidget(
      MaterialApp(
        home: LessonPlayerScreen(
          lesson: lesson,
          reduceMotion: true,
        ),
      ),
    );

    expect(find.byType(PageView), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);

    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 5'), findsOneWidget);
  });
}
