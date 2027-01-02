import 'dart:async';
import 'package:flutter/services.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import '../data/ai_chat_service.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_code_block.dart';
import '../widgets/ink_motion.dart';

class _AiMessage {
  const _AiMessage({
    required this.role,
    required this.content,
    this.isLive = true,
    this.errorMessage,
    this.modelLabel = '',
    this.citedTopics = const [],
    this.streaming = false,
  });

  final String role; // 'user' | 'assistant'
  final String content;
  final bool isLive;
  final String? errorMessage;
  final String modelLabel;
  final List<String> citedTopics;
  final bool streaming;

  _AiMessage copyWith({
    String? content,
    bool? isLive,
    String? errorMessage,
    bool? streaming,
  }) =>
      _AiMessage(
        role: role,
        content: content ?? this.content,
        isLive: isLive ?? this.isLive,
        errorMessage: errorMessage,
        modelLabel: modelLabel,
        citedTopics: citedTopics,
        streaming: streaming ?? this.streaming,
      );
}

class AiScreen extends StatefulWidget {
  const AiScreen({
    super.key,
    required this.onShowToast,
    this.topics,
    this.aiConfig = const AiEndpointConfig(),
    this.onSaveAiConfig,
    this.onSaveAsNote,
    this.onOpenCodeInWorkbench,
    this.httpClientFactory,
    this.prefillPrompt,
    this.prefillExtraContext,
    this.prefillExtraLabel,
    this.prefillTopicId,
    this.prefillToken = 0,
    this.reduceMotion = false,
  });

  final ValueChanged<String> onShowToast;
  final List<TopicItem>? topics;
  final AiEndpointConfig aiConfig;
  final ValueChanged<AiEndpointConfig>? onSaveAiConfig;
  final void Function(String topicId, String note)? onSaveAsNote;
  final void Function(String code, String language)? onOpenCodeInWorkbench;
  final http.Client Function()? httpClientFactory;
  final String? prefillPrompt;
  final String? prefillExtraContext;
  final String? prefillExtraLabel;
  final String? prefillTopicId;
  final int prefillToken;
  final bool reduceMotion;

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final Set<String> _selectedIds = {};
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_AiMessage> _messages = [];
  String _extraContext = '';
  String _extraLabel = '';
  bool _sending = false;
  http.Client? _activeClient;
  StreamSubscription<AiChatReply>? _activeSub;
  int _requestSeq = 0;

  List<TopicItem> get _topics => widget.topics ?? SeedData.topics;

  @override
  void initState() {
    super.initState();
    if (_topics.isNotEmpty) {
      _selectedIds.add(_topics.first.id);
    }
    _applyPrefillIfNeeded();
  }

  @override
  void didUpdateWidget(covariant AiScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.topics != widget.topics) {
      _selectedIds.clear();
      if (_topics.isNotEmpty) {
        _selectedIds.add(_topics.first.id);
      }
      // 切换知识包后清空多轮上下文，避免把上一个包的内容带入新对话。
      _cancelActiveRequest(notify: false);
      _messages.clear();
      _extraContext = '';
      _extraLabel = '';
    }
    if (widget.prefillToken != oldWidget.prefillToken) {
      _applyPrefillIfNeeded();
    }
  }

  void _applyPrefillIfNeeded() {
    final prompt = widget.prefillPrompt?.trim() ?? '';
    if (prompt.isEmpty && (widget.prefillExtraContext?.trim().isEmpty ?? true)) {
      return;
    }
    if (widget.prefillTopicId != null &&
        _topics.any((t) => t.id == widget.prefillTopicId)) {
      _selectedIds
        ..clear()
        ..add(widget.prefillTopicId!);
    }
    _extraContext = widget.prefillExtraContext?.trim() ?? '';
    _extraLabel = widget.prefillExtraLabel?.trim() ?? '';
    if (prompt.isNotEmpty) {
      _controller.value = TextEditingValue(
        text: prompt,
        selection: TextSelection.collapsed(offset: prompt.length),
      );
    }
  }

  @override
  void dispose() {
    _cancelActiveRequest(notify: false);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _cancelActiveRequest({required bool notify}) {
    _requestSeq++;
    final sub = _activeSub;
    final client = _activeClient;
    _activeSub = null;
    _activeClient = null;
    _sending = false;
    sub?.cancel();
    client?.close();
    if (notify && mounted) {
      setState(() {
        if (_messages.isNotEmpty && _messages.last.streaming) {
          final last = _messages.last;
          _messages[_messages.length - 1] = last.copyWith(
            streaming: false,
            errorMessage: last.content.isNotEmpty ? '已停止生成' : '已取消本次请求',
          );
        }
      });
    }
  }

  Future<void> _editEndpointConfig() async {
    final saved = await showDialog<AiEndpointConfig>(
      context: context,
      builder: (_) => _AiConfigDialog(initial: widget.aiConfig),
    );
    if (saved == null || widget.onSaveAiConfig == null) return;
    widget.onSaveAiConfig!(saved);
    widget.onShowToast(
      saved.isConfigured ? '已保存 AI 在线接口配置' : '已切换为离线预览模式',
    );
  }

  void _clearConversation() {
    _cancelActiveRequest(notify: false);
    setState(() {
      _messages.clear();
    });
  }

  void _scrollToBottom({bool force = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      final max = position.maxScrollExtent;
      if (max <= 0) return;
      // 用户上滑阅读历史时不强行拽回底部。
      if (!force && max - position.pixels > 240) return;
      if (widget.reduceMotion ||
          (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
        _scrollController.jumpTo(max);
      } else {
        _scrollController.animateTo(
          max,
          duration: InkWeaveTokens.snappyDuration,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  List<AiChatTurn> _buildHistoryPayload() {
    final turns = <AiChatTurn>[];
    for (final m in _messages) {
      if (!m.isLive || m.streaming || m.content.trim().isEmpty) continue;
      turns.add(AiChatTurn(role: m.role, content: m.content));
    }
    if (turns.length > 12) {
      return turns.sublist(turns.length - 12);
    }
    return turns;
  }

  void _send(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    final selected = _topics.where((t) => _selectedIds.contains(t.id)).toList();
    final history = _buildHistoryPayload();
    final seq = ++_requestSeq;
    final client = widget.httpClientFactory?.call() ?? http.Client();
    _activeSub?.cancel();
    _activeClient?.close();
    _activeClient = client;
    final modelLabel = widget.aiConfig.model;
    final cited = [
      for (final t in selected) t.titleZh,
      if (_extraLabel.isNotEmpty) _extraLabel,
    ];

    setState(() {
      _sending = true;
      _messages.add(_AiMessage(role: 'user', content: trimmed));
      _messages.add(
        _AiMessage(
          role: 'assistant',
          content: '',
          isLive: widget.aiConfig.isConfigured,
          modelLabel: modelLabel,
          citedTopics: cited,
          streaming: true,
        ),
      );
      _controller.clear();
    });
    _scrollToBottom(force: true);

    final stream = AiChatService.streamAsk(
      question: trimmed,
      selectedTopics: selected,
      extraContext: _extraContext,
      config: widget.aiConfig,
      client: client,
      history: history,
    );

    late final StreamSubscription<AiChatReply> sub;
    var finished = false;
    void finishStream() {
      if (finished) return;
      finished = true;
      if (_activeClient == client) _activeClient = null;
      if (_activeSub == sub) _activeSub = null;
      client.close();
      if (!mounted || seq != _requestSeq) return;
      setState(() {
        _sending = false;
        if (_messages.isNotEmpty && _messages.last.role == 'assistant') {
          final last = _messages.last;
          _messages[_messages.length - 1] = last.copyWith(
            streaming: false,
            errorMessage: last.errorMessage,
          );
        }
      });
    }

    sub = stream.listen(
      (chunk) {
        if (!mounted || seq != _requestSeq) return;
        setState(() {
          if (_messages.isNotEmpty && _messages.last.role == 'assistant') {
            _messages[_messages.length - 1] = _messages.last.copyWith(
              content: chunk.content,
              isLive: chunk.isLive,
              errorMessage: chunk.errorMessage,
              streaming: true,
            );
          }
        });
        _scrollToBottom();
      },
      onError: (_) => finishStream(),
      onDone: finishStream,
      cancelOnError: true,
    );
    _activeSub = sub;
  }

  void _regenerateLast() {
    if (_sending) return;
    final lastUserIdx = _messages.lastIndexWhere((m) => m.role == 'user');
    if (lastUserIdx < 0) return;
    final prompt = _messages[lastUserIdx].content;
    setState(() {
      _messages.removeRange(lastUserIdx, _messages.length);
    });
    _send(prompt);
  }

  Future<void> _openContextSheet() async {
    final topics = _topics;
    final updated = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ContextPickerSheet(
        topics: topics,
        initialSelected: Set<String>.from(_selectedIds),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() {
      _selectedIds
        ..clear()
        ..addAll(updated);
    });
  }

  List<String> _dynamicQuickPrompts() {
    if (_extraLabel.isNotEmpty) {
      return const ['用白话拆解重点', '有哪些易错点？', '给我一个最小示例'];
    }
    if (_selectedIds.length >= 2) {
      return const ['对比这些概念的差异', '串成一条学习路径', '考我一道综合题'];
    }
    if (_selectedIds.length == 1) {
      return const ['用生活例子讲一遍', '考我一道小陷阱题', '给我一段报错示例'];
    }
    return const ['帮我制定 15 分钟入门计划', '推荐一个 Python 练手题', '什么是时间复杂度'];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final selectedTopics =
        _topics.where((t) => _selectedIds.contains(t.id)).toList();
    final roundCount = _messages.where((m) => m.role == 'user').length;
    final quickPrompts = _dynamicQuickPrompts();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scrollController,
            physics: inkBounceScrollPhysics,
            padding: const EdgeInsets.fromLTRB(
              InkWeaveTokens.groupedInset,
              16,
              InkWeaveTokens.groupedInset,
              12,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('AI 助手', style: textTheme.displayLarge),
                          const SizedBox(height: 4),
                          Text(
                            widget.aiConfig.isConfigured
                                ? '已配置 ${widget.aiConfig.model}'
                                : '尚未连接模型',
                            style: textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (roundCount > 0)
                      IconButton(
                        tooltip: '清空对话',
                        onPressed: _sending ? null : _clearConversation,
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                      ),
                    TextButton.icon(
                      onPressed: _editEndpointConfig,
                      icon: Icon(
                        Icons.tune_rounded,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                      label: Text(
                        widget.aiConfig.isConfigured ? '已配置' : '未连接',
                        style: textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // 紧凑显式上下文条：点击展开可搜索节点抽屉
              GroupedCard(
                onTap: _openContextSheet,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '参考节点 · ${_selectedIds.length}',
                                style: textTheme.labelMedium,
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.unfold_more_rounded,
                                size: 15,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              for (final t in selectedTopics.take(2)) t.titleZh,
                              if (selectedTopics.length > 2)
                                '等 ${selectedTopics.length} 项',
                              if (_extraLabel.isNotEmpty) _extraLabel,
                              if (selectedTopics.isEmpty && _extraLabel.isEmpty)
                                '未勾选节点（仅发送当前提问）',
                            ].join(' · '),
                            style: textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (_extraContext.isNotEmpty)
                      IconButton(
                        tooltip: '移除附加参考',
                        onPressed: () => setState(() {
                          _extraContext = '';
                          _extraLabel = '';
                        }),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                  ],
                ),
              ),
              if (_messages.isEmpty) ...[
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.aiConfig.isConfigured
                            ? '仅发送勾选的上下文内容；未勾选的笔记、密钥与终端历史不会上传。'
                            : '离线状态下可先查看本地节点摘要；配置 HTTPS 接口后即可启用流式问答与代码高亮解释。',
                        style: textTheme.bodyMedium?.copyWith(height: 1.55),
                      ),
                      if (!widget.aiConfig.isConfigured) ...[
                        const SizedBox(height: 10),
                        OutlinedButton(
                          onPressed: _editEndpointConfig,
                          style: OutlinedButton.styleFrom(
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('连接模型'),
                        ),
                        if (selectedTopics.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          GroupedCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.menu_book_rounded,
                                      size: 16,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '这个节点',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                for (var i = 0;
                                    i < selectedTopics.length && i < 2;
                                    i++) ...[
                                  if (i > 0) ...[
                                    const SizedBox(height: 10),
                                    Divider(
                                      height: 1,
                                      thickness: InkWeaveTokens.separatorWidth,
                                      color: scheme.outlineVariant
                                          .withValues(alpha: 0.6),
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          selectedTopics[i].titleZh,
                                          style: textTheme.titleSmall,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              scheme.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(
                                            InkWeaveTokens.radiusPill,
                                          ),
                                        ),
                                        child: Text(
                                          selectedTopics[i].difficultyLabel,
                                          style: textTheme.labelSmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (selectedTopics[i]
                                      .summaryZh
                                      .trim()
                                      .isNotEmpty) ...[
                                    const SizedBox(height: 6),
                                    Text(
                                      selectedTopics[i].summaryZh.trim(),
                                      style: textTheme.bodySmall?.copyWith(
                                        height: 1.55,
                                        color: scheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ],
                                const SizedBox(height: 10),
                                Text(
                                  '连接模型后可继续追问。',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.onSurfaceVariant
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ] else ...[
                const SizedBox(height: 16),
                for (var i = 0; i < _messages.length; i++) ...[
                  if (_messages[i].role == 'user')
                    _buildUserBubble(scheme, textTheme, _messages[i].content)
                  else
                    _buildAssistantDoc(
                      context,
                      scheme,
                      textTheme,
                      isDark,
                      _messages[i],
                      isLast: i == _messages.length - 1,
                      selectedTopics: selectedTopics,
                    ),
                  const SizedBox(height: 16),
                ],
              ],
            ],
          ),
        ),
        // 底部输入区：自动适配 Scaffold.extendBody 留白，避免真机双重内边距
        Padding(
          padding: EdgeInsets.fromLTRB(
            InkWeaveTokens.groupedInset,
            6,
            InkWeaveTokens.groupedInset,
            MediaQuery.paddingOf(context).bottom > 0
                ? MediaQuery.paddingOf(context).bottom + 6
                : 12,
          ),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_messages.isEmpty || !_sending)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final quick in quickPrompts)
                          ActionChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              quick,
                              style: const TextStyle(fontSize: 12),
                            ),
                            onPressed: _sending ? null : () => _send(quick),
                          ),
                      ],
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 3,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: _sending ? null : (v) => _send(v),
                        decoration: const InputDecoration(
                          hintText: '问点什么…',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _sending
                          ? () => _cancelActiveRequest(notify: true)
                          : (_controller.text.trim().isEmpty
                              ? null
                              : () => _send(_controller.text)),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, InkWeaveTokens.minTouch),
                        shape: const StadiumBorder(),
                      ),
                      child: Text(_sending ? '停止' : '发送'),
                    ),
                  ],
                ),
              ],
            ),
        ),
      ],
    );
  }

  Widget _buildUserBubble(
    ColorScheme scheme,
    TextTheme textTheme,
    String text,
  ) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(6),
          ),
        ),
        child: SelectableText(
          text,
          style: textTheme.bodyMedium?.copyWith(color: scheme.onPrimary),
        ),
      ),
    );
  }

  Widget _buildAssistantDoc(
    BuildContext context,
    ColorScheme scheme,
    TextTheme textTheme,
    bool isDark,
    _AiMessage msg, {
    required bool isLast,
    required List<TopicItem> selectedTopics,
  }) {
    final noMotion = widget.reduceMotion ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    final label = msg.isLive
        ? (msg.modelLabel.isEmpty ? widget.aiConfig.model : msg.modelLabel)
        : '离线本地摘要';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: textTheme.labelSmall),
              if (msg.streaming && msg.content.isEmpty) ...[
                const SizedBox(width: 10),
                InkBreathingStatus(
                  label: '正在思考',
                  reduceMotion: noMotion,
                ),
              ],
            ],
          ),
          if (msg.errorMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              msg.errorMessage!,
              style: textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ],
          if (msg.content.isNotEmpty) ...[
            const SizedBox(height: 8),
            GptMarkdown(
              msg.content,
              style: textTheme.bodyLarge?.copyWith(
                fontSize: 15.5,
                height: 1.62,
                color: scheme.onSurface,
              ),
              styleSheet: const GptMarkdownStyleSheet(
                blockSpacing: 10,
                codeBlock: CodeBlockStyle(
                  highlightWhileStreaming: false,
                  backgroundColor: InkWeaveTokens.terminalBg,
                ),
              ),
              codeBuilder: (ctx, lang, code, closed) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: InkCodeBlock(
                  code: code,
                  language: lang,
                  highlight: closed,
                  onCopied: () => widget.onShowToast('已复制代码'),
                  onOpenInWorkbench: widget.onOpenCodeInWorkbench == null
                      ? null
                      : () => widget.onOpenCodeInWorkbench!(code, lang),
                ),
              ),
            ),
          ],
          if (msg.citedTopics.isNotEmpty && !msg.streaming) ...[
            const SizedBox(height: 8),
            Text(
              '引用：${msg.citedTopics.take(4).join(' · ')}',
              style: textTheme.labelSmall,
            ),
          ],
          if (!msg.streaming && msg.content.isNotEmpty) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                IconButton(
                  tooltip: '复制回复',
                  iconSize: 17,
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: msg.content));
                    widget.onShowToast('已复制回复');
                  },
                  icon: const Icon(Icons.content_copy_rounded),
                ),
                if (widget.onSaveAsNote != null && selectedTopics.isNotEmpty)
                  IconButton(
                    tooltip: '存为「${selectedTopics.first.titleZh}」笔记',
                    iconSize: 18,
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      widget.onSaveAsNote!(
                        selectedTopics.first.id,
                        msg.content,
                      );
                      widget.onShowToast(
                        '已存为「${selectedTopics.first.titleZh}」笔记',
                      );
                    },
                    icon: const Icon(Icons.bookmark_add_outlined),
                  ),
                if (isLast)
                  IconButton(
                    tooltip: '重新生成',
                    iconSize: 18,
                    visualDensity: VisualDensity.compact,
                    onPressed: _regenerateLast,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
              ],
            ),
          ],
          if (!isLast) ...[
            const SizedBox(height: 6),
            const GroupedSeparator(indent: 0),
          ],
        ],
      ),
    );
  }
}

class _ContextPickerSheet extends StatefulWidget {
  const _ContextPickerSheet({
    required this.topics,
    required this.initialSelected,
  });

  final List<TopicItem> topics;
  final Set<String> initialSelected;

  @override
  State<_ContextPickerSheet> createState() => _ContextPickerSheetState();
}

class _ContextPickerSheetState extends State<_ContextPickerSheet> {
  late Set<String> _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initialSelected);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final q = _query.trim().toLowerCase();
    final filtered = widget.topics
        .where((t) =>
            q.isEmpty ||
            t.titleZh.toLowerCase().contains(q) ||
            t.summaryZh.toLowerCase().contains(q))
        .toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(InkWeaveTokens.radiusLarge),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.outline.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text('选择上下文节点', style: textTheme.titleMedium),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _selected
                      ..clear()
                      ..addAll(widget.topics.map((e) => e.id));
                  }),
                  child: const Text('全选'),
                ),
                TextButton(
                  onPressed: () => setState(() => _selected.clear()),
                  child: const Text('清空'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: '搜索节点标题或摘要',
                prefixIcon: Icon(Icons.search, size: 18),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const GroupedSeparator(),
              itemBuilder: (_, idx) {
                final t = filtered[idx];
                final checked = _selected.contains(t.id);
                return CheckboxListTile(
                  value: checked,
                  title: Text(t.titleZh, style: textTheme.titleSmall),
                  subtitle: Text(
                    t.summaryZh,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                  onChanged: (v) => setState(() {
                    if (v == true) {
                      _selected.add(t.id);
                    } else {
                      _selected.remove(t.id);
                    }
                  }),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(context, _selected),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, InkWeaveTokens.minTouch),
                  shape: const StadiumBorder(),
                ),
                child: Text('完成（已选 ${_selected.length} 项）'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 接口配置弹窗：支持常用 OpenAI 兼容 HTTPS 服务预设与真实连通性测试。
class _AiConfigDialog extends StatefulWidget {
  const _AiConfigDialog({required this.initial});

  final AiEndpointConfig initial;

  @override
  State<_AiConfigDialog> createState() => _AiConfigDialogState();
}

class _AiConfigDialogState extends State<_AiConfigDialog> {
  late final TextEditingController _baseCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _keyCtrl;
  bool _testing = false;
  String? _testMessage;
  bool _testOk = false;

  static const _presets = [
    ('OpenAI', 'https://api.openai.com/v1', 'gpt-4o-mini'),
    ('DeepSeek', 'https://api.deepseek.com/v1', 'deepseek-chat'),
    ('硅基流动', 'https://api.siliconflow.cn/v1', 'Qwen/Qwen2.5-7B-Instruct'),
  ];

  @override
  void initState() {
    super.initState();
    _baseCtrl = TextEditingController(text: widget.initial.baseUrl);
    _modelCtrl = TextEditingController(text: widget.initial.model);
    _keyCtrl = TextEditingController(text: widget.initial.apiKey);
  }

  @override
  void dispose() {
    _baseCtrl.dispose();
    _modelCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  AiEndpointConfig _currentConfig() => AiEndpointConfig(
        baseUrl: _baseCtrl.text.trim(),
        model: _modelCtrl.text.trim().isEmpty
            ? 'gpt-4o-mini'
            : _modelCtrl.text.trim(),
        apiKey: _keyCtrl.text.trim(),
      );

  Future<void> _runTest() async {
    setState(() {
      _testing = true;
      _testMessage = null;
    });
    final res = await AiChatService.testConnection(_currentConfig());
    if (!mounted) return;
    setState(() {
      _testing = false;
      _testOk = res.ok;
      _testMessage = res.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return AlertDialog(
      title: const Text('OpenAI 兼容接口设置'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (int i = 0; i < _presets.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: ActionChip(
                      visualDensity: VisualDensity.compact,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          _presets[i].$1,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      onPressed: () {
                        _baseCtrl.text = _presets[i].$2;
                        _modelCtrl.text = _presets[i].$3;
                        setState(() => _testMessage = null);
                      },
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _baseCtrl,
              minLines: 1,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'HTTPS Base URL',
                hintText: 'https://api.openai.com/v1',
                helperText: '通常以 /v1 结尾，请勿重复填写 /chat/completions',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _modelCtrl,
              decoration: const InputDecoration(
                labelText: '模型名称',
                hintText: 'gpt-4o-mini',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _keyCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'API Key',
                hintText: 'sk-...',
                helperText: '仅存本机安全存储，不随备份导出',
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _testing ? null : _runTest,
                child: Text(_testing ? '测试中…' : '测试连接'),
              ),
            ),
            if (_testMessage != null) ...[
              const SizedBox(height: 6),
              Text(
                _testMessage!,
                style: textTheme.bodySmall?.copyWith(
                  color: _testOk ? InkWeaveTokens.lightSuccess : scheme.error,
                ),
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
          onPressed: () => Navigator.pop(context, _currentConfig()),
          child: const Text('保存'),
        ),
      ],
    );
  }
}
