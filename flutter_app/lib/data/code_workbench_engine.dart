import '../models/codetree_models.dart';

/// 代码运行结果模型（供输出视窗、Diff 对照与诊断引擎共享）。
class WorkbenchRunResult {
  const WorkbenchRunResult({
    required this.stdout,
    required this.stderr,
    required this.exitCode,
    required this.elapsedMs,
    this.errorLine,
    this.engineLabel = 'local-rules',
  });

  final String stdout;
  final String stderr;
  final int exitCode;
  final int elapsedMs;
  final int? errorLine;
  final String engineLabel;

  bool get isSuccess => exitCode == 0 && stderr.isEmpty;
}

/// 可插拔代码运行后端接口：当前使用本地规则引擎，后续可无缝接入端侧轻量解释器（Python/JS 沙箱）。
abstract class CodeRunnerBackend {
  String get label;

  Future<WorkbenchRunResult> execute({
    required String code,
    String language = 'python',
    CodeExample? referenceExample,
  });
}

/// 单行 Diff 类型。
enum DiffLineKind { equal, added, removed }

class DiffLine {
  const DiffLine({
    required this.kind,
    required this.text,
    this.lineNumber,
  });

  final DiffLineKind kind;
  final String text;
  final int? lineNumber;
}

/// 结构化诊断与渐进式提示（对齐 Exercism 风格：先方向、再定位、最后给最小补丁）。
class WorkbenchDiagnosis {
  const WorkbenchDiagnosis({
    required this.summary,
    required this.hint1,
    required this.hint2,
    required this.followUp,
    this.issueLine,
    this.suggestedCode,
    this.isFromAi = false,
  });

  final String summary;
  final String hint1;
  final String hint2;
  final String followUp;
  final int? issueLine;
  final String? suggestedCode;
  final bool isFromAi;
}

/// 零依赖本地规则运行后端：安全检测常见语法问题并模拟基础输出，绝不执行原生 Shell。
class LocalRuleRunnerBackend implements CodeRunnerBackend {
  const LocalRuleRunnerBackend();

  @override
  String get label => 'local-rules';

  @override
  Future<WorkbenchRunResult> execute({
    required String code,
    String language = 'python',
    CodeExample? referenceExample,
  }) async {
    final sw = Stopwatch()..start();
    final trimmed = code.trim();
    if (trimmed.isEmpty) {
      sw.stop();
      return WorkbenchRunResult(
        stdout: '',
        stderr: '代码为空，请先在上方编写区输入内容。',
        exitCode: 1,
        elapsedMs: sw.elapsedMilliseconds,
        errorLine: 1,
        engineLabel: label,
      );
    }

    // 1. 基础引号/括号/冒号检查
    final syntaxError = CodeWorkbenchEngine.findBasicSyntaxIssue(code);
    if (syntaxError != null) {
      sw.stop();
      return WorkbenchRunResult(
        stdout: '',
        stderr: syntaxError.$2,
        exitCode: 1,
        elapsedMs: sw.elapsedMilliseconds,
        errorLine: syntaxError.$1,
        engineLabel: label,
      );
    }

    // 2. 若与当前参考示例一致（忽略首尾空白），直接返回标准输出
    if (referenceExample != null &&
        code.trim() == referenceExample.code.trim()) {
      sw.stop();
      return WorkbenchRunResult(
        stdout: referenceExample.expectedOutput,
        stderr: '',
        exitCode: 0,
        elapsedMs: sw.elapsedMilliseconds,
        engineLabel: label,
      );
    }

    // 3. 安全解析基础 print(...) 行（字符串字面量或数字字面量）
    final printed = <String>[];
    final printPattern = RegExp(r'^\s*print\((.*)\)\s*$');
    for (final line in code.split('\n')) {
      final match = printPattern.firstMatch(line);
      if (match == null) continue;
      final arg = match.group(1)!.trim();
      if ((arg.startsWith('"') && arg.endsWith('"') && arg.length >= 2) ||
          (arg.startsWith("'") && arg.endsWith("'") && arg.length >= 2)) {
        printed.add(arg.substring(1, arg.length - 1));
      } else if (RegExp(r'^-?\d+(\.\d+)?$').hasMatch(arg)) {
        printed.add(arg);
      } else {
        printed.add(arg);
      }
    }

    sw.stop();
    if (printed.isNotEmpty) {
      return WorkbenchRunResult(
        stdout: '${printed.join('\n')}\n',
        stderr: '',
        exitCode: 0,
        elapsedMs: sw.elapsedMilliseconds,
        engineLabel: label,
      );
    }

    return WorkbenchRunResult(
      stdout: referenceExample != null ? '' : '(已完成静态检查，无 print 输出)',
      stderr: '',
      exitCode: 0,
      elapsedMs: sw.elapsedMilliseconds,
      engineLabel: label,
    );
  }
}

class CodeWorkbenchEngine {
  const CodeWorkbenchEngine._();

  /// 检测最常见的新手语法问题，返回 (1-based 行号, 中文错误提示)。
  static (int, String)? findBasicSyntaxIssue(String code) {
    final lines = code.split('\n');
    for (int i = 0; i < lines.length; i++) {
      final raw = lines[i];
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;

      final singleQuotes = "'".allMatches(line).length;
      final doubleQuotes = '"'.allMatches(line).length;
      if (singleQuotes.isOdd) {
        return (i + 1, '第 ${i + 1} 行：单引号未成对闭合。');
      }
      if (doubleQuotes.isOdd) {
        return (i + 1, '第 ${i + 1} 行：双引号未成对闭合。');
      }

      if (RegExp(r'^(if|elif|else|for|while|def|class)\b').hasMatch(line) &&
          !line.endsWith(':')) {
        return (i + 1, '第 ${i + 1} 行：复合语句末尾可能缺少英文冒号 ":"。');
      }

      if (RegExp(r'^(if|elif|while)\s+.*[^=!<>]=[^=]').hasMatch(line)) {
        return (i + 1, '第 ${i + 1} 行：条件判断中疑似把比较 "==" 误写成了赋值 "="。');
      }
    }

    final openParen = '('.allMatches(code).length;
    final closeParen = ')'.allMatches(code).length;
    if (openParen != closeParen) {
      return (1, '括号数量不匹配：左括号 $openParen 个，右括号 $closeParen 个。');
    }
    return null;
  }

  /// 计算预期输出与实际输出的逐行对照 Diff。
  static List<DiffLine> computeLineDiff(String expected, String actual) {
    final expLines = expected.replaceAll('\r\n', '\n').split('\n');
    final actLines = actual.replaceAll('\r\n', '\n').split('\n');
    // 去掉末尾纯空行带来的多余噪音比较
    while (expLines.isNotEmpty && expLines.last.isEmpty) {
      expLines.removeLast();
    }
    while (actLines.isNotEmpty && actLines.last.isEmpty) {
      actLines.removeLast();
    }
    final maxLen =
        expLines.length > actLines.length ? expLines.length : actLines.length;
    final out = <DiffLine>[];
    for (int i = 0; i < maxLen; i++) {
      final hasExp = i < expLines.length;
      final hasAct = i < actLines.length;
      if (hasExp && hasAct && expLines[i] == actLines[i]) {
        out.add(DiffLine(
          kind: DiffLineKind.equal,
          text: expLines[i],
          lineNumber: i + 1,
        ));
      } else {
        if (hasExp) {
          out.add(DiffLine(
            kind: DiffLineKind.removed,
            text: expLines[i],
            lineNumber: i + 1,
          ));
        }
        if (hasAct) {
          out.add(DiffLine(
            kind: DiffLineKind.added,
            text: actLines[i],
            lineNumber: i + 1,
          ));
        }
      }
    }
    return out;
  }

  static bool hasDiff(List<DiffLine> diff) =>
      diff.any((line) => line.kind != DiffLineKind.equal);

  /// 生成离线 3 级渐进诊断报告。
  static WorkbenchDiagnosis diagnoseLocally({
    required String code,
    required WorkbenchRunResult runResult,
    CodeExample? referenceExample,
  }) {
    if (!runResult.isSuccess) {
      final lineHint = runResult.errorLine != null
          ? '重点查看第 ${runResult.errorLine} 行的符号配对与缩进。'
          : '先检查报错行及其上一行是否有未闭合的符号。';
      return WorkbenchDiagnosis(
        summary: runResult.stderr,
        hint1: '代码还没有通过基础检查，先别急着改整段，逐行核对标点与语法结构。',
        hint2: lineHint,
        issueLine: runResult.errorLine,
        suggestedCode: referenceExample?.code,
        followUp: '修复后点击「运行」，试试把输出文字改成你自己的名字再跑一遍。',
      );
    }

    if (referenceExample != null) {
      final diff = computeLineDiff(
        referenceExample.expectedOutput,
        runResult.stdout,
      );
      if (!hasDiff(diff)) {
        return const WorkbenchDiagnosis(
          summary: '输出与预期完全一致！',
          hint1: '你已经正确跑通了本节示例。',
          hint2: '所有行在内容、空格和标点上都与标准结果匹配。',
          followUp: '试着修改一个变量或字符串值，观察输出如何变化。',
        );
      }
      return WorkbenchDiagnosis(
        summary: '代码已运行，但输出与预期存在差异。',
        hint1: '切换到「对照」标签，对比红色（预期）和绿色（实际）两行的差异。',
        hint2: '重点检查中文标点、大小写、多余空格或遗漏的 print 输出。',
        suggestedCode: referenceExample.code,
        followUp: '对齐输出后，试着不用复制粘贴再手敲一遍核心语句。',
      );
    }

    return const WorkbenchDiagnosis(
      summary: '未发现明显语法问题。',
      hint1: '当前代码通过了本地基础检查。',
      hint2: '如需深入分析性能或边界情况，可配置在线 AI 接口后点击「AI 诊断」。',
      followUp: '加一行 print 输出中间变量，有助于观察程序执行过程。',
    );
  }
}
