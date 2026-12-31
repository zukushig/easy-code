import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';

class TerminalScreen extends StatefulWidget {
  const TerminalScreen({
    super.key,
    required this.onShowToast,
    this.examples,
    this.activePackId,
  });

  final ValueChanged<String> onShowToast;
  final List<CodeExample>? examples;
  final String? activePackId;

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final TextEditingController _cmdController = TextEditingController();
  String _command = 'help';
  String _output = '沙箱就绪：允许 help / ls / cat / run / clear';
  String? _selectedGuess;
  int _streak = 0;

  @override
  void dispose() {
    _cmdController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TerminalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activePackId != widget.activePackId) {
      _selectedGuess = null;
      _command = 'help';
      _output = '已挂载知识包：${widget.activePackId ?? 'core.seed'}';
    }
  }

  void _runPreset(String rawCmd, String packId,
      [List<CodeExample> examples = const []]) {
    final cmd = rawCmd.trim();
    if (cmd.isEmpty) return;
    final matched = cmd.startsWith('run ')
        ? examples.where((e) => e.id == cmd.substring(4).trim()).toList()
        : const <CodeExample>[];
    setState(() {
      _command = cmd;
      if (cmd == 'help') {
        _output = '可用白名单命令：help / ls / cat $packId / run <示例ID> / clear';
      } else if (cmd == 'ls') {
        _output =
            'manifest.json  topics.json  terms.json  edges.json  examples/';
      } else if (cmd == 'clear') {
        _output = '(已清屏)';
      } else if (cmd.startsWith('cat ')) {
        _output = '已挂载知识包 $packId 元数据（离线只读）';
      } else if (cmd.startsWith('run ')) {
        _output = matched.isNotEmpty
            ? '${matched.first.code}\n---\n输出：${matched.first.expectedOutput}'
            : '未找到示例 ID：「${cmd.substring(4).trim()}」，可先点下方示例卡片查看 ID。';
      } else {
        _output = '已拦截非白名单命令：「$cmd」\n仅允许 help / ls / cat / run / clear';
      }
      _cmdController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final packId = widget.activePackId ?? 'core.seed';
    final examples = (widget.examples != null && widget.examples!.isNotEmpty)
        ? widget.examples!
        : SeedData.examples;
    final quiz = examples.first;
    final options = [quiz.expectedOutput, 'None', 'SyntaxError'];

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        InkWeaveTokens.groupedInset,
        16,
        InkWeaveTokens.groupedInset,
        InkWeaveTokens.scrollBottomClearance,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('安全终端', style: textTheme.displayLarge),
              const SizedBox(height: 4),
              Text(
                'sandbox://app-private/$packId',
                style: textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final cmd in ['help', 'ls', 'cat $packId', 'clear'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: _command == cmd,
                    label: Text(cmd,
                        style: const TextStyle(fontFamily: 'monospace')),
                    shape: const StadiumBorder(),
                    onSelected: (_) => _runPreset(cmd, packId),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _cmdController,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                onSubmitted: (v) => _runPreset(v, packId, examples),
                decoration: InputDecoration(
                  hintText: '输入白名单命令（如 ls、run ${quiz.id}）',
                  prefixIcon: const Icon(Icons.terminal, size: 18),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () =>
                  _runPreset(_cmdController.text, packId, examples),
              style: FilledButton.styleFrom(shape: const StadiumBorder()),
              child: const Text('执行'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GroupedCard(
          color: InkWeaveTokens.terminalBg,
          borderColor: InkWeaveTokens.terminalLine,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            '\$ $_command',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 14,
                              color: InkWeaveTokens.terminalBlue,
                            ),
                          ),
                        ),
                        const Text(
                          'exit 0',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: InkWeaveTokens.terminalGreen,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(
                        height: 0.5,
                        thickness: 0.5,
                        color: InkWeaveTokens.terminalLine,
                      ),
                    ),
                    Text(
                      _output,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        color: InkWeaveTokens.terminalFg,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                color: InkWeaveTokens.terminalBgSecondary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => _runPreset('help', packId),
                      child: const Text(
                        '查看帮助',
                        style:
                            TextStyle(color: Color(0xFFAEAEB2), fontSize: 12),
                      ),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: '\$ $_command\n$_output'),
                            );
                            widget.onShowToast('已复制终端输出');
                          },
                          child: const Text(
                            '复制输出',
                            style: TextStyle(
                              color: InkWeaveTokens.terminalBlue,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _runPreset('clear', packId),
                          child: const Text(
                            '清屏',
                            style: TextStyle(
                                color: Color(0xFFAEAEB2), fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GroupedCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('先猜后跑 · 微测验', style: textTheme.titleSmall),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius:
                              BorderRadius.circular(InkWeaveTokens.radiusPill),
                        ),
                        child: Text('连胜 $_streak',
                            style: const TextStyle(fontSize: 11)),
                      ),
                      if (_streak > 0)
                        TextButton(
                          onPressed: () => setState(() => _streak = 0),
                          child:
                              const Text('重置', style: TextStyle(fontSize: 11)),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: InkWeaveTokens.terminalBg,
                  borderRadius:
                      BorderRadius.circular(InkWeaveTokens.radiusSmall),
                ),
                child: Text(
                  quiz.code,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: InkWeaveTokens.terminalFg,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final opt in options)
                    FilterChip(
                      selected: _selectedGuess == opt,
                      label: Text(opt,
                          style: const TextStyle(fontFamily: 'monospace')),
                      shape: const StadiumBorder(),
                      onSelected: (_) {
                        final ok = opt == quiz.expectedOutput;
                        setState(() {
                          if (_selectedGuess == null) {
                            _streak = ok ? _streak + 1 : 0;
                          }
                          _selectedGuess = opt;
                          _command = 'run ${quiz.id}';
                          _output = ok
                              ? '✓ 猜对了！\n输出：${quiz.expectedOutput}'
                              : '✕ 再想想：你猜的是「$opt」\n实际输出：${quiz.expectedOutput}';
                        });
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('代码示例（${examples.length}）', style: textTheme.titleMedium),
        ),
        const SizedBox(height: 10),
        for (final ex in examples) ...[
          GroupedCard(
            onTap: () {
              setState(() {
                _command = 'run ${ex.id}';
                _output = '${ex.code}\n---\n输出：${ex.expectedOutput}';
              });
            },
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ex.titleZh, style: textTheme.titleSmall),
                const SizedBox(height: 4),
                Text(ex.explanationZh, style: textTheme.bodySmall),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: InkWeaveTokens.terminalBg,
                    borderRadius:
                        BorderRadius.circular(InkWeaveTokens.radiusSmall),
                  ),
                  child: Text(
                    ex.code,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: InkWeaveTokens.terminalFg,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
