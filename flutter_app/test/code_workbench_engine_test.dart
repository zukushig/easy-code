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
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': content}
                }
              ]
            }),
          ),
          200,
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

    test('matchesExpectedOutput handles exact, contains, regex, and invalid regex',
        () {
      expect(
        CodeWorkbenchEngine.matchesExpectedOutput(
          expected: '你好\n',
          actual: '你好\n',
          validationMode: 'exact',
        ),
        isTrue,
      );
      expect(
        CodeWorkbenchEngine.matchesExpectedOutput(
          expected: 'CodeTree',
          actual: '你好，CodeTree\n',
          validationMode: 'contains',
        ),
        isTrue,
      );
      expect(
        CodeWorkbenchEngine.matchesExpectedOutput(
          expected: r'^\d{4}-\d{2}-\d{2}$',
          actual: '2027-01-01\n',
          validationMode: 'regex',
        ),
        isTrue,
      );
      expect(
        CodeWorkbenchEngine.matchesExpectedOutput(
          expected: r'[unclosed',
          actual: 'anything',
          validationMode: 'regex',
        ),
        isFalse,
      );
    });

    test('diagnoseLocally prefers solutionCode and honors validationMode', () {
      const drill = CodeExample(
        id: 'drill.contains',
        titleZh: '微练',
        explanationZh: '输出包含 OK',
        code: 'print("...")',
        expectedOutput: 'OK',
      );
      const runOk = WorkbenchRunResult(
        stdout: 'status: OK\n',
        stderr: '',
        exitCode: 0,
        elapsedMs: 1,
      );
      final passDiag = CodeWorkbenchEngine.diagnoseLocally(
        code: 'print("status: OK")',
        runResult: runOk,
        referenceExample: drill,
        validationMode: 'contains',
        solutionCode: 'print("OK")',
      );
      expect(passDiag.summary, '输出符合预期！');

      const runFail = WorkbenchRunResult(
        stdout: 'status: FAIL\n',
        stderr: '',
        exitCode: 0,
        elapsedMs: 1,
      );
      final failDiag = CodeWorkbenchEngine.diagnoseLocally(
        code: 'print("status: FAIL")',
        runResult: runFail,
        referenceExample: drill,
        validationMode: 'contains',
        solutionCode: 'print("OK")',
      );
      expect(failDiag.suggestedCode, 'print("OK")');
      expect(failDiag.hint2, contains('contains'));
    });

    test('micro drill starter code must not auto-pass via reference shortcut',
        () async {
      const drill = CodeExample(
        id: 'drill.basics.variables',
        titleZh: '微练',
        explanationZh: '把 name 改为 InkWeave 并打印',
        code: 'name = "CodeTree"\nprint(name)',
        expectedOutput: 'InkWeave\n',
        isDrill: true,
      );
      const runner = LocalRuleRunnerBackend();
      final res = await runner.execute(code: drill.code, referenceExample: drill);
      expect(res.stdout.trim(), isNot('InkWeave'));
      final diag = CodeWorkbenchEngine.diagnoseLocally(
        code: drill.code,
        runResult: res,
        referenceExample: drill,
      );
      expect(diag.summary, isNot(contains('一致')));
      expect(diag.summary, contains('差异'));
    });

    test('non-Python literal prints are parsed without Python syntax checks',
        () async {
      const runner = LocalRuleRunnerBackend();
      final res = await runner.execute(
        code: 'const city = "Tokyo";\nconsole.log("Tokyo");',
        language: 'javascript',
      );
      expect(res.isSuccess, isTrue);
      expect(res.stdout.trim(), 'Tokyo');
      final diag = CodeWorkbenchEngine.diagnoseLocally(
        code: 'console.log("Tokyo");',
        runResult: res,
        referenceExample: const CodeExample(
          id: 'drill.js',
          titleZh: 'JS 微练',
          explanationZh: '输出 Tokyo',
          code: 'console.log("Osaka");',
          expectedOutput: 'Tokyo',
          isDrill: true,
        ),
        validationMode: 'contains',
      );
      expect(diag.summary, '输出符合预期！');
    });

    test('empty expected output is not trivially matched', () {
      expect(
        CodeWorkbenchEngine.matchesExpectedOutput(
          expected: '',
          actual: 'anything',
          validationMode: 'contains',
        ),
        isFalse,
      );
      expect(
        CodeWorkbenchEngine.matchesExpectedOutput(
          expected: '',
          actual: 'anything',
          validationMode: 'regex',
        ),
        isFalse,
      );
    });
  });
}
