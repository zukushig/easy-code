import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/ai_chat_service.dart';
import '../data/code_workbench_engine.dart';
import '../data/github_easy_code_repo.dart';
import '../data/remote_sandbox_runner_backend.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/code_symbol_bar.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_motion.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({
    super.key,
    required this.onShowToast,
    this.activePackId,
    this.examples,
    this.aiConfig = const AiEndpointConfig(),
    this.injectedExample,
    this.injectedLanguage,
    this.injectedValidationMode,
    this.injectedSolutionCode,
    this.injectedExampleToken = 0,
    this.runnerBackend,
    this.runnerConfig = const RunnerConfig(),
    this.onSaveRunnerConfig,
  });

  final ValueChanged<String> onShowToast;
  final String? activePackId;
  final List<CodeExample>? examples;
  final AiEndpointConfig aiConfig;
  final CodeExample? injectedExample;
  final String? injectedLanguage;
  final String? injectedValidationMode;
  final String? injectedSolutionCode;
  final int injectedExampleToken;
  final CodeRunnerBackend? runnerBackend;
  final RunnerConfig runnerConfig;
  final ValueChanged<RunnerConfig>? onSaveRunnerConfig;

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

/// 离线沙箱安全命令解析器（纯函数，保留供单元测试与安全命令面板复用）。
String resolveSandboxCommand(
  String rawCmd, {
  required String packId,
  List<CodeExample> examples = const [],
}) {
  final cmd = rawCmd.trim();
  if (cmd.isEmpty) return '';
  final parts = cmd.split(RegExp(r'\s+'));
  final verb = parts.first.toLowerCase();
  final arg = cmd.length > parts.first.length
      ? cmd.substring(parts.first.length).trim()
      : '';

  if (verb == 'help' && arg.isEmpty) {
    return '可用白名单命令：help / ls / cat $packId / run <示例ID> / clear';
  }
  if (verb == 'ls' && arg.isEmpty) {
    return 'manifest.json  topics.json  terms.json  edges.json  examples/';
  }
  if (verb == 'clear' && arg.isEmpty) {
    return '(已清屏)';
  }
  if (verb == 'cat') {
    final allowed = <String>{
      packId,
      'manifest.json',
      'topics.json',
      'terms.json',
      'edges.json',
    };
    if (arg.isEmpty ||
        arg.contains('..') ||
        arg.contains('/') ||
        arg.contains('\\') ||
        !allowed.contains(arg)) {
      return '已拦截不安全或未知目标：「$arg」\n仅允许读取 $packId 或 manifest.json / topics.json / terms.json / edges.json';
    }
    return '已挂载知识包 $packId 元数据（$arg，离线只读）';
  }
  if (verb == 'run') {
    final matched = examples.where((e) => e.id == arg).toList();
    return matched.isNotEmpty
        ? '${matched.first.code}\n---\n输出：${matched.first.expectedOutput}'
        : '未找到示例 ID：「$arg」，可先点下方示例卡片查看 ID。';
  }
  return '已拦截非白名单命令：「$cmd」\n仅允许 help / ls / cat / run / clear';
}


String _editorFilenameFor(String? language) => switch ((language ?? '').toLowerCase()) {
      'javascript' || 'js' => 'main.js',
      'typescript' || 'ts' => 'main.ts',
      'kotlin' || 'kt' => 'Main.kt',
      'rust' || 'rs' => 'main.rs',
      'go' || 'golang' => 'main.go',
      'sql' => 'query.sql',
      'bash' || 'shell' || 'sh' => 'script.sh',
      'dart' => 'main.dart',
      _ => 'main.py',
    };

class _TerminalScreenState extends State<TerminalScreen> {
  CodeRunnerBackend get _runner =>
      widget.runnerBackend ?? const LocalRuleRunnerBackend();

  Future<void> _openRunnerSettings() async {
    final cb = widget.onSaveRunnerConfig;
    if (cb == null) return;
    final next = await showDialog<RunnerConfig>(
      context: context,
      builder: (_) => _RunnerConfigDialog(initial: widget.runnerConfig),
    );
    if (next == null || !mounted) return;
    cb(next);
  }

  final TextEditingController _editorController = TextEditingController();
  final FocusNode _editorFocusNode = FocusNode();
  final ScrollController _editorScrollController = ScrollController();
  final TextEditingController _cmdController = TextEditingController();

  int _selectedExampleIndex = 0;
  int _lowerTab = 0; // 0: 输出, 1: 对照 Diff, 2: 诊断建议
  int _hintLevel = 0; // 0: 未展开, 1: hint1, 2: hint2, 3: 补丁预览
  double _editorRatio = 0.50;
  String? _undoSnapshot;
  bool _diagnosing = false;
  bool _symbolBarVisible = true; // 3.9.2 符号栏默认展开
  bool _shellExpanded = false;   // 3.6.0 命令行练习默认折叠
  int _diagnoseSeq = 0;

  CodeExample? _overrideExample;
  WorkbenchRunResult? _lastRun;
  WorkbenchDiagnosis? _diagnosis;
  String _command = 'help';
  String _shellOutput = '沙箱就绪：允许 help / ls / cat / run / clear';
  final List<String> _history = [];

  List<CodeExample> get _examples =>
      (widget.examples != null && widget.examples!.isNotEmpty)
          ? widget.examples!
          : SeedData.examples;

  CodeExample get _currentExample =>
      _overrideExample ??
      _examples[_selectedExampleIndex.clamp(0, _examples.length - 1)];

  @override
  void initState() {
    super.initState();
    if (widget.injectedExample != null) {
      _overrideExample = widget.injectedExample;
    }
    _loadExample(_currentExample, silent: true);
  }

  @override
  void didUpdateWidget(covariant TerminalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.injectedExample != null &&
        widget.injectedExampleToken != oldWidget.injectedExampleToken) {
      final ex = widget.injectedExample!;
      _overrideExample = ex;
      _loadExample(ex, silent: true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onShowToast('已载入示例「${ex.titleZh}」');
      });
      return;
    }
    if (oldWidget.activePackId != widget.activePackId) {
      _overrideExample = null;
      _selectedExampleIndex = 0;
      _command = 'help';
      _shellOutput = '已挂载知识包：${widget.activePackId ?? 'core.seed'}';
      _loadExample(_currentExample, silent: true);
    }
  }

  @override
  void dispose() {
    _editorController.dispose();
    _editorFocusNode.dispose();
    _editorScrollController.dispose();
    _cmdController.dispose();
    super.dispose();
  }

  void _loadExample(CodeExample ex, {bool silent = false}) {
    _editorController.text = ex.code;
    _undoSnapshot = null;
    _hintLevel = 0;
    _diagnoseSeq += 1;
    _diagnosing = false;
    _lastRun = null;
    _diagnosis = null;
    if (!silent) {
      setState(() {});
      widget.onShowToast('已载入示例「${ex.titleZh}」');
    }
  }

  String get _currentLanguage {
    if (_overrideExample != null) {
      final language = widget.injectedLanguage?.trim();
      if (language != null && language.isNotEmpty) return language;
    }
    return 'python';
  }

  String get _currentValidationMode =>
      _overrideExample != null ? (widget.injectedValidationMode ?? 'exact') : 'exact';

  String? get _currentSolutionCode =>
      _overrideExample != null ? widget.injectedSolutionCode : null;

  void _onCodeChanged(String _) {
    // 文本变更后，旧的诊断请求与结果都应失效。
    _diagnoseSeq += 1;
    if (_diagnosing) {
      setState(() => _diagnosing = false);
    }
  }

  Future<void> _runEditorCode() async {
    final seq = ++_diagnoseSeq;
    final codeSnapshot = _editorController.text;
    final exampleSnapshot = _currentExample;
    final language = _currentLanguage;
    final validationMode = _currentValidationMode;
    final solutionCode = _currentSolutionCode;
    if (_diagnosing) {
      setState(() => _diagnosing = false);
    }
    final res = await _runner.execute(
      code: codeSnapshot,
      language: language,
      referenceExample: exampleSnapshot,
    );
    final diag = CodeWorkbenchEngine.diagnoseLocally(
      code: codeSnapshot,
      runResult: res,
      referenceExample: exampleSnapshot,
      validationMode: validationMode,
      solutionCode: solutionCode,
    );
    if (!mounted || seq != _diagnoseSeq) return;
    setState(() {
      _lastRun = res;
      _diagnosis = diag;
      _hintLevel = 0;
      _lowerTab = res.isSuccess ? 0 : 2;
    });
  }

  Future<void> _requestAiDiagnosis() async {
    if (_diagnosing) return;
    final seq = ++_diagnoseSeq;
    final codeSnapshot = _editorController.text;
    final exampleSnapshot = _currentExample;
    final language = _currentLanguage;
    setState(() {
      _diagnosing = true;
      _lowerTab = 2;
    });
    // 始终基于当前代码快照重新运行，避免复用上一次（可能已过期）的 _lastRun。
    final currentRun = await _runner.execute(
      code: codeSnapshot,
      language: language,
      referenceExample: exampleSnapshot,
    );
    if (!mounted || seq != _diagnoseSeq) return;
    setState(() => _lastRun = currentRun);
    final diag = await AiChatService.diagnoseCode(
      code: codeSnapshot,
      runResult: currentRun,
      config: widget.aiConfig,
      referenceExample: exampleSnapshot,
    );
    if (!mounted ||
        seq != _diagnoseSeq ||
        _editorController.text != codeSnapshot ||
        _currentExample.id != exampleSnapshot.id) {
      return;
    }
    setState(() {
      _diagnosis = diag;
      _diagnosing = false;
      _hintLevel = diag.isFromAi ? 1 : _hintLevel;
    });
    widget.onShowToast(
      diag.isFromAi ? '已完成 AI 结构化诊断' : '未配置或离线，已使用本地规则诊断',
    );
  }

  void _applyPatch() {
    final patch = _diagnosis?.suggestedCode;
    if (patch == null || patch.isEmpty) return;
    setState(() {
      _undoSnapshot = _editorController.text;
      _editorController.text = patch;
    });
    widget.onShowToast('已应用修复建议，可随时撤销');
    _runEditorCode();
  }

  void _undoPatch() {
    final prev = _undoSnapshot;
    if (prev == null) return;
    _diagnoseSeq += 1;
    setState(() {
      _editorController.text = prev;
      _undoSnapshot = null;
      _diagnosing = false;
    });
    widget.onShowToast('已撤销补丁修改');
  }

  void _runShellCommand(String rawCmd, String packId) {
    final cmd = rawCmd.trim();
    if (cmd.isEmpty) return;
    final output =
        resolveSandboxCommand(cmd, packId: packId, examples: _examples);
    setState(() {
      _command = cmd;
      _shellOutput = output;
      if (cmd.toLowerCase() != 'clear') {
        _history.remove(cmd);
        _history.insert(0, cmd);
        if (_history.length > 6) _history.removeLast();
      }
      _cmdController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final packId = widget.activePackId ?? 'core.seed';
    final run = _lastRun;
    final diffLines = run != null
        ? CodeWorkbenchEngine.computeLineDiff(
            _currentExample.expectedOutput,
            run.stdout,
          )
        : const <DiffLine>[];
    final hasDiff = CodeWorkbenchEngine.hasDiff(diffLines);

    return ListView(
      physics: inkBounceScrollPhysics,
      padding: const EdgeInsets.fromLTRB(
        InkWeaveTokens.groupedInset,
        14,
        InkWeaveTokens.groupedInset,
        InkWeaveTokens.scrollBottomClearance,
      ),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('开发工作台', style: textTheme.displayLarge),
                  Text(
                    '$packId · ${_currentExample.titleZh}（后端：${_runner.label}）',
                    style: textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (widget.onSaveRunnerConfig != null)
              TextButton(
                onPressed: _openRunnerSettings,
                child: Text(widget.runnerConfig.isConfigured ? '沙箱✓' : '沙箱'),
              ),
            TextButton(
              onPressed: () => _loadExample(_currentExample),
              child: const Text('重置'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // 示例快选条
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              if (_overrideExample != null)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    selected: true,
                    label: Text(_overrideExample!.titleZh,
                        style: const TextStyle(fontSize: 12)),
                    shape: const StadiumBorder(),
                    onSelected: (_) => _loadExample(_overrideExample!),
                  ),
                ),
              for (int i = 0; i < _examples.take(8).length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    selected:
                        _overrideExample == null && i == _selectedExampleIndex,
                    label: Text(_examples[i].titleZh,
                        style: const TextStyle(fontSize: 12)),
                    shape: const StadiumBorder(),
                    onSelected: (_) {
                      setState(() {
                        _overrideExample = null;
                        _selectedExampleIndex = i;
                      });
                      _loadExample(_examples[i]);
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // 上层编写区 + 可拖拽分屏分隔条 + 下层运行视窗
        GroupedCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 上层：代码编写区
              Container(
                color: isDark ? const Color(0xFF0D1117) : const Color(0xFF16181D),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${_editorFilenameFor(_overrideExample != null ? widget.injectedLanguage : null)} · 编写区',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF9DA5B4),
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (_undoSnapshot != null)
                                  TextButton(
                                    onPressed: _undoPatch,
                                    child: const Text('撤销',
                                        style: TextStyle(
                                            color: Color(0xFFFFD60A),
                                            fontSize: 12)),
                                  ),
                                IconButton(
                                  tooltip: _symbolBarVisible ? '收起符号栏' : '展开符号栏',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => setState(() =>
                                      _symbolBarVisible = !_symbolBarVisible),
                                  icon: Icon(
                                    _symbolBarVisible
                                        ? Icons.keyboard_hide_outlined
                                        : Icons.keyboard_alt_outlined,
                                    size: 16,
                                    color: const Color(0xFF9DA5B4),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _diagnosing ? null : _requestAiDiagnosis,
                                  icon: const Icon(Icons.troubleshoot_rounded,
                                      size: 15, color: Color(0xFF64D2FF)),
                                  label: Text(
                                    _diagnosing ? '诊断中' : 'AI诊断',
                                    style: const TextStyle(
                                        fontSize: 12, color: Color(0xFF64D2FF)),
                                  ),
                                ),
                                FilledButton.icon(
                                  onPressed: _runEditorCode,
                                  icon: const Icon(Icons.play_arrow_rounded, size: 16),
                                  label: const Text('运行', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFF2EDE3),
                                    foregroundColor: const Color(0xFF171614),
                                    visualDensity: VisualDensity.compact,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      height: (_editorController.text.split('\n').length <= 4 ? 120.0 : (260 * _editorRatio)).clamp(110.0, 210.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRect(
                            child: AnimatedBuilder(
                              animation: Listenable.merge([
                                _editorController,
                                _editorScrollController,
                              ]),
                              builder: (_, __) {
                                final lineCount =
                                    _editorController.text.split('\n').length;
                                final nums = List.generate(
                                  lineCount,
                                  (i) => '${i + 1}',
                                ).join('\n');
                                final offset = _editorScrollController.hasClients
                                    ? _editorScrollController.offset
                                    : 0.0;
                                return Transform.translate(
                                  offset: Offset(0, -offset),
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 10),
                                    child: Text(
                                      nums,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 13,
                                        height: 1.45,
                                        color: Color(0xFF6E7681),
                                        fontFeatures: [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          Expanded(
                            child: Semantics(
                              label: '代码编辑区，当前示例 ${_currentExample.titleZh}',
                              textField: true,
                              child: TextField(
                                controller: _editorController,
                                focusNode: _editorFocusNode,
                                scrollController: _editorScrollController,
                                onChanged: _onCodeChanged,
                                expands: true,
                                maxLines: null,
                                minLines: null,
                                cursorColor: const Color(0xFF64D2FF),
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 13,
                                  height: 1.45,
                                  color: Color(0xFFF5F5F7),
                                ),
                                decoration: const InputDecoration(
                                  isDense: true,
                                  filled: true,
                                  fillColor: Colors.transparent,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  hintText: '在此编写或修改代码...',
                                  hintStyle:
                                      TextStyle(color: Color(0xFF8B949E)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_symbolBarVisible) ...[
                    const SizedBox(height: 6),
                    CodeSymbolBar(
                      controller: _editorController,
                      focusNode: _editorFocusNode,
                      onChanged: _onCodeChanged,
                      indent: ((_overrideExample != null
                                  ? widget.injectedLanguage
                                  : null) ??
                              'python')
                          .toLowerCase()
                          .contains('python')
                          ? '    '
                          : '  ',
                    ),
                    ],
                  ],
                ),
              ),
              // 可拖拽分隔条（支持读屏增减高度比例）
              Semantics(
                label: '调整代码编辑区与输出视窗比例',
                value: '${(_editorRatio * 100).round()}%',
                increasedValue: '${((_editorRatio + 0.08).clamp(0.35, 0.72) * 100).round()}%',
                decreasedValue: '${((_editorRatio - 0.08).clamp(0.35, 0.72) * 100).round()}%',
                slider: true,
                onIncrease: () => setState(
                    () => _editorRatio = (_editorRatio + 0.08).clamp(0.35, 0.72)),
                onDecrease: () => setState(
                    () => _editorRatio = (_editorRatio - 0.08).clamp(0.35, 0.72)),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                onVerticalDragUpdate: (details) {
                  setState(() {
                    _editorRatio = (_editorRatio + details.delta.dy / 360)
                        .clamp(0.35, 0.72);
                  });
                },
                child: Container(
                  height: 18,
                  color: scheme.surfaceContainerHighest,
                  alignment: Alignment.center,
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.outline.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              ),
              // 下层：产物运行视窗（输出 / 对照 / 诊断）
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                for (final entry in [
                                  (0, '输出'),
                                  (1, hasDiff && run != null ? '对照 •' : '对照'),
                                  (2, run != null && !run.isSuccess ? '诊断 !' : '诊断'),
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: Semantics(
                                      button: true,
                                      selected: _lowerTab == entry.$1,
                                      label: '切换到${entry.$2}视图',
                                      child: ChoiceChip(
                                        selected: _lowerTab == entry.$1,
                                        label: Text(entry.$2,
                                            style: const TextStyle(fontSize: 12)),
                                        shape: const StadiumBorder(),
                                        onSelected: (_) =>
                                            setState(() => _lowerTab = entry.$1),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (run != null) ...[
                          const SizedBox(width: 6),
                          Text(
                            '${run.engineLabel} · exit ${run.exitCode} · ${run.elapsedMs}ms',
                            style: textTheme.labelSmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (run == null)
                      Text('点击运行查看结果',
                          style: textTheme.bodySmall)
                    else if (_lowerTab == 0)
                      _OutputPane(
                        run: run,
                        onCopy: () {
                          Clipboard.setData(ClipboardData(
                            text: run.isSuccess ? run.stdout : run.stderr,
                          ));
                          widget.onShowToast('已复制运行结果');
                        },
                      )
                    else if (_lowerTab == 1)
                      _DiffPane(diffLines: diffLines)
                    else if (_diagnosis == null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            if (_diagnosing) ...[
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 10),
                              const Text('正在诊断代码，请稍候...'),
                            ] else
                              const Text('点击右上角「运行」或「AI诊断」查看建议。'),
                          ],
                        ),
                      )
                    else
                      _DiagnosisPane(
                        diagnosis: _diagnosis!,
                        hintLevel: _hintLevel,
                        onNextHint: () => setState(() =>
                            _hintLevel = (_hintLevel + 1).clamp(0, 3)),
                        onApplyPatch: _diagnosis!.suggestedCode != null
                            ? _applyPatch
                            : null,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // 折叠保留：受控沙箱命令行
        GroupedCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _shellExpanded = !_shellExpanded),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('命令行练习', style: textTheme.titleSmall),
                      ),
                      Text(
                        _shellExpanded ? '收起' : '展开',
                        style: textTheme.labelSmall,
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _shellExpanded
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: 18,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              if (_shellExpanded) ...[
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final cmd in ['help', 'ls', 'cat $packId', 'clear'])
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          label: Text(cmd,
                              style: const TextStyle(
                                  fontFamily: 'monospace', fontSize: 11)),
                          shape: const StadiumBorder(),
                          onPressed: () => _runShellCommand(cmd, packId),
                        ),
                      ),
                  ],
                ),
              ),
              if (_history.isNotEmpty) ...[
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Text('最近：', style: textTheme.labelSmall),
                      for (final cmd in _history)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ActionChip(
                            label: Text(cmd,
                                style: const TextStyle(fontSize: 11)),
                            shape: const StadiumBorder(),
                            onPressed: () => _runShellCommand(cmd, packId),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cmdController,
                      onSubmitted: (v) => _runShellCommand(v, packId),
                      decoration: const InputDecoration(
                        hintText: '输入命令（help / ls）',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () =>
                        _runShellCommand(_cmdController.text, packId),
                    child: const Text('执行'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '\$ $_command\n$_shellOutput',
                style: textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
              ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _OutputPane extends StatelessWidget {
  const _OutputPane({required this.run, required this.onCopy});

  final WorkbenchRunResult run;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = run.isSuccess
        ? (run.stdout.isEmpty ? '(无输出)' : run.stdout.trimRight())
        : run.stderr;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(InkWeaveTokens.radiusSmall),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SelectableText(
              text,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: run.isSuccess ? scheme.onSurface : scheme.error,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded, size: 16),
            tooltip: '复制输出',
            onPressed: onCopy,
          ),
        ],
      ),
    );
  }
}

class _DiffPane extends StatelessWidget {
  const _DiffPane({required this.diffLines});

  final List<DiffLine> diffLines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (diffLines.isEmpty) {
      return Text('暂无可对照输出。', style: Theme.of(context).textTheme.bodySmall);
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(InkWeaveTokens.radiusSmall),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in diffLines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 1.5),
              child: Text(
                '${switch (line.kind) { DiffLineKind.removed => '- ', DiffLineKind.added => '+ ', DiffLineKind.equal => '  ' }}${line.text}',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: switch (line.kind) {
                    DiffLineKind.removed => const Color(0xFFFF3B30),
                    DiffLineKind.added => const Color(0xFF248A3D),
                    DiffLineKind.equal => scheme.onSurface,
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DiagnosisPane extends StatelessWidget {
  const _DiagnosisPane({
    required this.diagnosis,
    required this.hintLevel,
    required this.onNextHint,
    this.onApplyPatch,
  });

  final WorkbenchDiagnosis diagnosis;
  final int hintLevel;
  final VoidCallback onNextHint;
  final VoidCallback? onApplyPatch;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(diagnosis.summary, style: textTheme.bodyMedium)),
            if (diagnosis.isFromAi)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(InkWeaveTokens.radiusPill),
                ),
                child: Text('AI 教练', style: textTheme.labelSmall),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (hintLevel >= 1) ...[
          Text('提示 1（思路）：${diagnosis.hint1}', style: textTheme.bodySmall),
          const SizedBox(height: 4),
        ],
        if (hintLevel >= 2) ...[
          Text('提示 2（定位）：${diagnosis.hint2}', style: textTheme.bodySmall),
          const SizedBox(height: 4),
        ],
        if (hintLevel >= 3) ...[
          if (diagnosis.suggestedCode != null &&
              diagnosis.suggestedCode!.trim().isNotEmpty) ...[
            Text('参考实现预览：', style: textTheme.labelSmall),
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(InkWeaveTokens.radiusSmall),
              ),
              child: SelectableText(
                diagnosis.suggestedCode!,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text('举一反三：${diagnosis.followUp}', style: textTheme.bodySmall),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          children: [
            if (hintLevel < 3)
              OutlinedButton(
                onPressed: onNextHint,
                style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                child: Text(
                  hintLevel == 0
                      ? '看提示 1（方向）'
                      : hintLevel == 1
                          ? '看提示 2（定位）'
                          : '看举一反三',
                ),
              ),
            if (onApplyPatch != null)
              FilledButton(
                onPressed: onApplyPatch,
                style: FilledButton.styleFrom(shape: const StadiumBorder()),
                child: const Text('应用修复建议'),
              ),
          ],
        ),
      ],
    );
  }
}


class _RunnerConfigDialog extends StatefulWidget {
  const _RunnerConfigDialog({required this.initial});

  final RunnerConfig initial;

  @override
  State<_RunnerConfigDialog> createState() => _RunnerConfigDialogState();
}

class _RunnerConfigDialogState extends State<_RunnerConfigDialog> {
  late bool _enabled;
  late final TextEditingController _endpointCtrl;
  late final TextEditingController _keyCtrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _enabled = widget.initial.enabled;
    _endpointCtrl = TextEditingController(text: widget.initial.endpoint);
    _keyCtrl = TextEditingController(text: widget.initial.apiKey);
  }

  @override
  void dispose() {
    _endpointCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final endpoint = _endpointCtrl.text.trim();
    if (_enabled &&
        (endpoint.isEmpty || !GitHubEasyCodeRepo.isSafeHttpsUrl(endpoint))) {
      setState(() => _error = '启用时请输入合法的 https:// 沙箱地址');
      return;
    }
    Navigator.pop(
      context,
      RunnerConfig(
        enabled: _enabled,
        endpoint: endpoint,
        apiKey: _keyCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(InkWeaveTokens.radiusSmall);
    InputDecoration deco(String label, {String? hint, String? helper}) =>
        InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helper,
          border: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.primary, width: 1.5),
          ),
        );

    return AlertDialog(
      title: const Text('远端代码沙箱'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('启用远端沙箱'),
              subtitle: const Text('发送代码、输入与超时参数至你配置的 HTTPS 接口；API Key 默认不随备份导出，失败或关闭时回退本地规则模拟'),
              value: _enabled,
              onChanged: (v) => setState(() {
                _enabled = v;
                _error = null;
              }),
            ),
            if (_enabled) ...[
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(InkWeaveTokens.radiusTag),
                ),
                child: Text(
                  '数据边界：仅发送代码、标准输入与超时参数至你配置的 HTTPS 服务；'
                  'API Key 默认不随备份导出；关闭开关或超时失败将立即回退本地规则模拟。',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
            const SizedBox(height: 8),
            TextField(
              controller: _endpointCtrl,
              keyboardType: TextInputType.url,
              cursorColor: scheme.primary,
              decoration: deco(
                'HTTPS Endpoint',
                hint: 'https://sandbox.example.com/run',
                helper: '禁用重定向，流式响应上限 128KB',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _keyCtrl,
              obscureText: true,
              cursorColor: scheme.primary,
              decoration: deco(
                'API Key（可选）',
                hint: 'Bearer Token',
                helper: '仅存本机安全存储，不随备份导出',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('保存'),
        ),
      ],
    );
  }
}
