import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:inkweave_codetree/models/lesson_v2_models.dart';
import 'package:inkweave_codetree/screens/lesson_player_screen.dart';

void main() {
  final sampleJson = {
    'schemaVersion': 2,
    'id': 'basics.variables',
    'title': '变量与赋值',
    'difficulty': 'beginner',
    'prereq': ['basics.what-is-programming'],
    'terms': ['变量', '赋值'],
    'hook': '变量是贴在值上面的名字标签。',
    'predict': {
      'language': 'python',
      'code': 'a = 1\nb = a\na = 2\nprint(b)',
      'options': [
        {'label': '2', 'isCorrect': false, 'feedback': '赋值不是公式联动。'},
        {'label': '1', 'isCorrect': true, 'feedback': 'b 依然指向 1。'},
      ],
    },
    'pitfall': '不要混用 = 和 ==。',
    'drill': {
      'prompt': '把 name 改为 InkWeave 并打印。',
      'starterCode': 'name = "CodeTree"\nprint(name)',
      'expectedOutput': 'InkWeave\n',
      'hints': ['只改第一行引号里的文字。'],
    },
    'review': {
      'question': 'b 的值是多少？',
      'answer': '1。',
    },
  };

  test('parses LessonV2 JSON accurately', () {
    final lesson = LessonV2.fromJson(sampleJson);
    expect(lesson.id, 'basics.variables');
    expect(lesson.predict.options.length, 2);
    expect(lesson.drill.hints.length, 1);
  });

  testWidgets('LessonPlayerScreen shows targeted feedback on predict options',
      (tester) async {
    final lesson = LessonV2.fromJson(sampleJson);
    await tester.pumpWidget(
      MaterialApp(home: LessonPlayerScreen(lesson: lesson)),
    );

    expect(find.text('直觉引入'), findsOneWidget);
    await tester.tap(find.text('下一步'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('2'));
    await tester.pumpAndSettle();
    expect(find.textContaining('赋值不是公式联动'), findsOneWidget);

    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('b 依然指向 1'), findsOneWidget);
  });

  test('toDrillExample maps drill fields into CodeExample', () {
    final lesson = LessonV2.fromJson(sampleJson);
    final ex = lesson.toDrillExample();
    expect(ex.id, 'drill.basics.variables');
    expect(ex.titleZh, '微练 · 变量与赋值');
    expect(ex.explanationZh, '把 name 改为 InkWeave 并打印。');
    expect(ex.code, 'name = "CodeTree"\nprint(name)');
    expect(ex.expectedOutput, 'InkWeave\n');
  });

  test('DrillTask parses and round-trips optional language, validationMode and solutionCode', () {
    final task = DrillTask.fromJson({
      'language': 'kotlin',
      'prompt': '输出 Tokyo',
      'starterCode': 'println(city)',
      'expectedOutput': 'Tokyo\n',
      'validationMode': 'contains',
      'hints': ['用 Elvis 操作符'],
      'solutionCode': 'println(city ?: "Tokyo")',
    });
    expect(task.language, 'kotlin');
    expect(task.validationMode, 'contains');
    expect(task.solutionCode, 'println(city ?: "Tokyo")');
    final json = task.toJson();
    expect(json['language'], 'kotlin');
    expect(json['validationMode'], 'contains');
    expect(json['solutionCode'], 'println(city ?: "Tokyo")');
  });
}
