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

    final isPython = _isPythonLanguage(language);

    // 1. Python 代码执行基础引号/括号/冒号检查；其他语言不做 Python 语法误判。
    if (isPython) {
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
    }

    // 2. 若与当前参考示例一致（忽略首尾空白），直接返回标准输出。
    // 微练（isDrill）的 code 是待修改的 starterCode，绝不能用该捷径直接判通过。
    if (referenceExample != null &&
        !referenceExample.isDrill &&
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

    // 3. 安全解析各语言常见的字面量打印语句，不执行原生代码。
    final printed = _extractLiteralPrints(code, language);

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
    if (!isPython) {
      final display = language.trim().isEmpty ? '未知语言' : language.trim();
      return WorkbenchRunResult(
        stdout: '',
        stderr: '离线规则引擎仅支持 Python 与字面量打印预览，未能从当前 $display 代码中提取输出；请使用「AI诊断」或完整运行环境验证。',
        exitCode: 1,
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

  static bool _isPythonLanguage(String language) {
    final l = language.trim().toLowerCase();
    return l.isEmpty || l == 'python' || l == 'py' || l == 'python3';
  }

  static RegExp? _printPatternFor(String language) {
    switch (language.trim().toLowerCase()) {
      case '':
      case 'python':
      case 'py':
      case 'python3':
        return RegExp(r'^\s*print\((.*)\)\s*$');
      case 'javascript':
      case 'js':
      case 'typescript':
      case 'ts':
      case 'dart':
        return RegExp(r'^\s*(?:console\.log|print)\((.*)\)\s*;?\s*$');
      case 'kotlin':
      case 'kt':
      case 'java':
        return RegExp(r'^\s*(?:System\.out\.println|println)\((.*)\)\s*;?\s*$');
      case 'go':
      case 'golang':
        return RegExp(r'^\s*fmt\.Print(?:ln|f)?\((.*)\)\s*$');
      case 'rust':
      case 'rs':
        return RegExp(r'^\s*println!?\((.*)\)\s*;?\s*$');
      case 'bash':
      case 'shell':
      case 'sh':
        return RegExp(r'^\s*echo\s+(.*)$');
      default:
        return null;
    }
  }

  static String _evalPrintArg(String rawArg, Map<String, String> env) {
    final arg = rawArg.trim();
    if ((arg.startsWith('"') && arg.endsWith('"') && arg.length >= 2) ||
        (arg.startsWith("'") && arg.endsWith("'") && arg.length >= 2)) {
      return arg.substring(1, arg.length - 1);
    }
    if (env.containsKey(arg)) return env[arg]!;
    return arg;
  }

  static List<String> _extractLiteralPrints(String code, String language) {
    final pattern = _printPatternFor(language);
    if (pattern == null) return const [];
    final lang = language.toLowerCase();
    final isPython = lang == 'python' || lang == 'py';
    final assignRe = RegExp(r'^([A-Za-z_]\w*)\s*=\s*(.+)$');
    final forRangeRe = RegExp(r'^for\s+([A-Za-z_]\w*)\s+in\s+range\(\s*(\d+)\s*\)\s*:\s*$');
    final env = <String, String>{};
    final printed = <String>[];
    final lines = code.split('\n');

    int i = 0;
    while (i < lines.length) {
      final raw = lines[i];
      final trimmed = raw.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) {
        i += 1;
        continue;
      }

      if (isPython) {
        final forMatch = forRangeRe.firstMatch(trimmed);
        if (forMatch != null) {
          final loopVar = forMatch.group(1)!;
          final rawCount = int.tryParse(forMatch.group(2)!) ?? 0;
          final count = rawCount > 100 ? 100 : rawCount;
          final headerIndent = raw.length - raw.trimLeft().length;
          final body = <String>[];
          int j = i + 1;
          while (j < lines.length) {
            final bRaw = lines[j];
            if (bRaw.trim().isEmpty) {
              j += 1;
              continue;
            }
            final bIndent = bRaw.length - bRaw.trimLeft().length;
            if (bIndent <= headerIndent) break;
            body.add(bRaw.trim());
            j += 1;
          }
          for (int k = 0; k < count; k++) {
            final loopEnv = {...env, loopVar: '$k'};
            for (final bLine in body) {
              final pm = pattern.firstMatch(bLine);
              if (pm != null) {
                printed.add(_evalPrintArg(pm.group(1)!, loopEnv));
              }
            }
          }
          i = j;
          continue;
        }

        final assignMatch = assignRe.firstMatch(trimmed);
        if (assignMatch != null && !trimmed.startsWith('print(')) {
          final varName = assignMatch.group(1)!;
          final rhs = assignMatch.group(2)!.trim();
          env[varName] = _evalPrintArg(rhs, env);
          i += 1;
          continue;
        }
      }

      final match = pattern.firstMatch(raw);
      if (match != null) {
        printed.add(_evalPrintArg(match.group(1)!, env));
      }
      i += 1;
    }
    return printed;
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

  /// 按知识包 v2 的 `validationMode`（exact / contains / regex）校验输出。
  static bool matchesExpectedOutput({
    required String expected,
    required String actual,
    String validationMode = 'exact',
  }) {
    final mode = validationMode.trim().toLowerCase();
    final expNorm = expected.replaceAll('\r\n', '\n').trimRight();
    final actNorm = actual.replaceAll('\r\n', '\n').trimRight();
    if (mode == 'contains') {
      if (expNorm.isEmpty) return actNorm.isEmpty;
      return actNorm.contains(expNorm);
    }
    if (mode == 'regex') {
      if (expNorm.isEmpty) return actNorm.isEmpty;
      try {
        return RegExp(expNorm, multiLine: true).hasMatch(actNorm);
      } on FormatException {
        return false;
      }
    }
    return !hasDiff(computeLineDiff(expected, actual));
  }

  /// 生成离线 3 级渐进诊断报告。
  static WorkbenchDiagnosis diagnoseLocally({
    required String code,
    required WorkbenchRunResult runResult,
    CodeExample? referenceExample,
    String validationMode = 'exact',
    String? solutionCode,
  }) {
    final resolvedSolution =
        (solutionCode != null && solutionCode.trim().isNotEmpty)
            ? solutionCode
            : referenceExample?.code;
    if (!runResult.isSuccess) {
      final lineHint = runResult.errorLine != null
          ? '重点查看第 ${runResult.errorLine} 行的符号配对与缩进。'
          : '先检查报错行及其上一行是否有未闭合的符号。';
      return WorkbenchDiagnosis(
        summary: runResult.stderr,
        hint1: '代码还没有通过基础检查，先别急着改整段，逐行核对标点与语法结构。',
        hint2: lineHint,
        issueLine: runResult.errorLine,
        suggestedCode: resolvedSolution,
        followUp: '修复后点击「运行」，试试把输出文字改成你自己的名字再跑一遍。',
      );
    }

    if (validationMode.trim().toLowerCase() == 'free') {
      return const WorkbenchDiagnosis(
        summary: '代码已完成运行（自由预览模式，不比对预期输出）。',
        hint1: '可以继续修改参数或逻辑，再点「运行」观察输出变化。',
        hint2: '如需对照标准结果，请从学习页进入微课微练。',
        followUp: '试着调整 print 内容或新增一行输出。',
      );
    }

    if (referenceExample != null) {
      final normalizedMode = validationMode.trim().toLowerCase();
      final matched = matchesExpectedOutput(
        expected: referenceExample.expectedOutput,
        actual: runResult.stdout,
        validationMode: normalizedMode,
      );
      if (matched) {
        final isFlexible =
            normalizedMode == 'contains' || normalizedMode == 'regex';
        return WorkbenchDiagnosis(
          summary: isFlexible ? '输出符合预期！' : '输出与预期完全一致！',
          hint1: '你已经正确跑通了本节练习。',
          hint2: isFlexible
              ? '当前按「$normalizedMode」模式判题，已命中目标特征。'
              : '所有行在内容、空格和标点上都与标准结果匹配。',
          followUp: '试着修改一个变量或字符串值，观察输出如何变化。',
        );
      }
      return WorkbenchDiagnosis(
        summary: '代码已运行，但输出与预期存在差异。',
        hint1: '切换到「对照」标签，对比红色（预期）和绿色（实际）两行的差异。',
        hint2: normalizedMode == 'contains'
            ? '当前按「contains」模式判题，请确认输出中完整包含目标子串。'
            : normalizedMode == 'regex'
                ? '当前按「regex」模式判题，请核对输出格式是否匹配预期规则。'
                : '重点检查中文标点、大小写、多余空格或遗漏的 print 输出。',
        suggestedCode: resolvedSolution,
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
