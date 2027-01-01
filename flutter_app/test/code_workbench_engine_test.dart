import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:inkweave_codetree/data/ai_chat_service.dart';
import 'package:inkweave_codetree/data/code_workbench_engine.dart';
import 'package:inkweave_codetree/models/codetree_models.dart';

void main() {
  group('CodeWorkbenchEngine', () {
    const sample = CodeExample(
      id: 'ex.hello',
      titleZh: '你好',
      explanationZh: '输出问候语',
      code: 'print("你好，CodeTree")',
      expectedOutput: '你好，CodeTree\n',
    );

    test('computes equal and mismatched line diffs cleanly', () {
      final same =
          CodeWorkbenchEngine.computeLineDiff('你好\n', '你好\n');
      expect(CodeWorkbenchEngine.hasDiff(same), isFalse);

      final changed =
          CodeWorkbenchEngine.computeLineDiff('你好\n世界', '你好\n朋友');
      expect(CodeWorkbenchEngine.hasDiff(changed), isTrue);
      expect(changed.where((l) => l.kind == DiffLineKind.removed).length, 1);
      expect(changed.where((l) => l.kind == DiffLineKind.added).length, 1);
    });

    test('detects missing colon, unclosed quotes, and assignment in condition',
        () {
      expect(
        CodeWorkbenchEngine.findBasicSyntaxIssue('if x == 1\n  print(x)')?.$1,
        1,
      );
      expect(
        CodeWorkbenchEngine.findBasicSyntaxIssue('print("未闭合')?.$2,
        contains('双引号'),
      );
      expect(
        CodeWorkbenchEngine.findBasicSyntaxIssue('if x = 1:')?.$2,
        contains('=='),
      );
    });

    test('LocalRuleRunnerBackend runs valid print and returns structured diagnosis',
        () async {
      const runner = LocalRuleRunnerBackend();
      final ok = await runner.execute(
        code: 'print("你好，CodeTree")',
        referenceExample: sample,
      );
      expect(ok.isSuccess, isTrue);
      expect(ok.stdout.trim(), '你好，CodeTree');

      final bad = await runner.execute(
        code: 'print("你好',
        referenceExample: sample,
      );
      expect(bad.isSuccess, isFalse);
      final diag = CodeWorkbenchEngine.diagnoseLocally(
        code: 'print("你好',
        runResult: bad,
        referenceExample: sample,
      );
      expect(diag.suggestedCode, sample.code);
      expect(diag.hint1, isNotEmpty);
      expect(diag.hint2, isNotEmpty);
    });

    test('AiChatService.diagnoseCode parses fenced JSON and falls back cleanly',
        () async {
      const runResult = WorkbenchRunResult(
        stdout: '',
        stderr: '缺少引号',
        exitCode: 1,
        elapsedMs: 2,
        errorLine: 1,
      );
      final liveClient = MockClient((_) async {
        final payload = jsonEncode({
          'summary': '字符串缺少闭合引号',
          'hint1': '看第1行引号',
          'hint2': '末尾补上双引号',
          'issueLine': 1,
          'suggestedCode': 'print("你好")',
          'followUp': '试试单引号',
        });
        final content = '```json\n$payload\n```';
        return http.Response(
          jsonEncode({
            'choices': [
              {
                'message': {'content': content}
              }
            ]
          }),
          200,
          // 无 charset 时 http.Response 按 latin1 编码，中文内容会直接抛错，
          // 模拟真实接口的 UTF-8 JSON 响应头。
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final aiDiag = await AiChatService.diagnoseCode(
        code: 'print("你好',
        runResult: runResult,
        config: const AiEndpointConfig(
          baseUrl: 'https://api.example.com',
          apiKey: 'sk-test',
        ),
        referenceExample: sample,
        client: liveClient,
      );
      expect(aiDiag.isFromAi, isTrue);
      expect(aiDiag.summary, '字符串缺少闭合引号');

      final brokenClient =
          MockClient((_) async => http.Response('not-json', 500));
      final fallback = await AiChatService.diagnoseCode(
        code: 'print("你好',
        runResult: runResult,
        config: const AiEndpointConfig(
          baseUrl: 'https://api.example.com',
          apiKey: 'sk-test',
        ),
        referenceExample: sample,
        client: brokenClient,
      );
      expect(fallback.isFromAi, isFalse);
      expect(fallback.summary, '缺少引号');
    });
  });
}
