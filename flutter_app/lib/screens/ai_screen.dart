import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../data/ai_chat_service.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({
    super.key,
    required this.onShowToast,
    this.topics,
    this.aiConfig = const AiEndpointConfig(),
    this.onSaveAiConfig,
  });

  final ValueChanged<String> onShowToast;
  final List<TopicItem>? topics;
  final AiEndpointConfig aiConfig;
  final ValueChanged<AiEndpointConfig>? onSaveAiConfig;

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final Set<String> _selectedIds = {};
  final TextEditingController _controller = TextEditingController();
  final List<AiChatTurn> _history = [];
  String? _lastQuestion;
  String? _lastReply;
  bool _lastIsLive = false;
  String? _lastError;
  bool _sending = false;
  http.Client? _activeClient;
  int _requestSeq = 0;
  String _activeModelLabel = '';

  List<TopicItem> get _topics => widget.topics ?? SeedData.topics;

  @override
  void initState() {
    super.initState();
    if (_topics.isNotEmpty) {
      _selectedIds.add(_topics.first.id);
    }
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
      _history.clear();
      _lastQuestion = null;
      _lastReply = null;
      _lastError = null;
    }
  }

  @override
  void dispose() {
    _cancelActiveRequest(notify: false);
    _controller.dispose();
    super.dispose();
  }

  void _cancelActiveRequest({required bool notify}) {
    _requestSeq++;
    _activeClient?.close();
    _activeClient = null;
    if (notify && mounted) {
      setState(() {
        _sending = false;
        _lastError = '已取消本次请求';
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
      saved.isConfigured ? '已保存 AI 在线接口配置' : '已切换为离线上下文预览模式',
    );
  }

  void _clearConversation() {
    _history.clear();
    setState(() {
      _lastQuestion = null;
      _lastReply = null;
      _lastError = null;
    });
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    final selected = _topics.where((t) => _selectedIds.contains(t.id)).toList();
    final seq = ++_requestSeq;
    final client = http.Client();
    _activeClient?.close();
    _activeClient = client;
    final modelLabel = widget.aiConfig.model;
    setState(() {
      _sending = true;
      _activeModelLabel = modelLabel;
      _lastQuestion = trimmed;
      _lastReply = null;
      _lastError = null;
      _controller.clear();
    });
    AiChatReply reply;
    try {
      reply = await AiChatService.ask(
        question: trimmed,
        selectedTopics: selected,
        config: widget.aiConfig,
        client: client,
        history: List<AiChatTurn>.unmodifiable(_history),
      );
    } finally {
      if (_activeClient == client) {
        _activeClient = null;
      }
      client.close();
    }
    if (!mounted || seq != _requestSeq) return;
    setState(() {
      _sending = false;
      _lastReply = reply.content;
      _lastIsLive = reply.isLive;
      _lastError = reply.errorMessage;
      if (reply.isLive && !reply.cancelled) {
        _history.add(AiChatTurn(role: 'user', content: trimmed));
        _history.add(AiChatTurn(role: 'assistant', content: reply.content));
        // 仅保留最近 6 轮（12 条）消息，控制内存与请求体长度。
        if (_history.length > 12) {
          _history.removeRange(0, _history.length - 12);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final topics = _topics;
    final roundCount = _history.length ~/ 2;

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
                          ? '已连接 ${widget.aiConfig.model} · 显式上下文'
                          : '离线上下文预览 · 可配置 OpenAI 兼容接口',
                      style: textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _editEndpointConfig,
                child: const Text('接口'),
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
                  Expanded(
                    child: Text(
                      '显式上下文（${_selectedIds.length}）',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall,
                    ),
                  ),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => setState(() {
                          _selectedIds
                            ..clear()
                            ..addAll(topics.map((e) => e.id));
                        }),
                        child: const Text('全选', style: TextStyle(fontSize: 12)),
                      ),
                      if (_selectedIds.isNotEmpty)
                        TextButton(
                          onPressed: () => setState(() => _selectedIds.clear()),
                          child:
                              const Text('清空', style: TextStyle(fontSize: 12)),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final topic in topics)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          selected: _selectedIds.contains(topic.id),
                          label: Text(topic.titleZh,
                              style: const TextStyle(fontSize: 12)),
                          shape: const StadiumBorder(),
                          onSelected: (v) => setState(() {
                            if (v) {
                              _selectedIds.add(topic.id);
                            } else {
                              _selectedIds.remove(topic.id);
                            }
                          }),
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: GroupedSeparator(indent: 0),
              ),
              Text('未勾选的笔记、密钥与终端历史不会随提问发送。', style: textTheme.bodySmall),
            ],
          ),
        ),
        if (roundCount > 0) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('当前会话已保留 $roundCount 轮上下文', style: textTheme.labelSmall),
              TextButton(
                onPressed: _sending ? null : _clearConversation,
                child: const Text('清空对话', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ],
        if (_lastQuestion != null) ...[
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 320),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                  bottomRight: Radius.circular(6),
                ),
              ),
              child: Text(
                _lastQuestion!,
                style: textTheme.bodyMedium?.copyWith(color: scheme.onPrimary),
              ),
            ),
          ),
        ],
        if (_sending) ...[
          const SizedBox(height: 12),
          const Center(child: CircularProgressIndicator()),
        ] else if (_lastReply != null) ...[
          const SizedBox(height: 12),
          GroupedCard(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(22),
              topRight: Radius.circular(22),
              bottomRight: Radius.circular(22),
              bottomLeft: Radius.circular(6),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _lastIsLive
                            ? '在线回复 · ${_activeModelLabel.isEmpty ? widget.aiConfig.model : _activeModelLabel}'
                            : '离线上下文预览回复',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium,
                      ),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: _lastReply!));
                            widget.onShowToast('已复制回复');
                          },
                          child:
                              const Text('复制', style: TextStyle(fontSize: 12)),
                        ),
                        TextButton(
                          onPressed: _clearConversation,
                          child:
                              const Text('清空', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
                if (_lastError != null) ...[
                  const SizedBox(height: 4),
                  Text(_lastError!, style: textTheme.bodySmall),
                ],
                const SizedBox(height: 4),
                Text(
                  _lastReply!,
                  style:
                      textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final quick in const [
                '用生活例子再讲一遍',
                '考我一道小陷阱题',
                '给我一段故意报错的代码',
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(quick, style: const TextStyle(fontSize: 12)),
                    shape: const StadiumBorder(),
                    onPressed: _sending ? null : () => _send(quick),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                onChanged: (_) => setState(() {}),
                onSubmitted: _sending ? null : (v) => _send(v),
                decoration: const InputDecoration(
                  hintText: '输入问题（仅引用已选节点）',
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
              style: FilledButton.styleFrom(shape: const StadiumBorder()),
              child: Text(_sending ? '停止' : '发送'),
            ),
          ],
        ),
      ],
    );
  }
}

/// 接口配置弹窗：由 State 自身创建并释放 3 个 TextEditingController，避免关闭动画期间被提前释放。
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

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('OpenAI 兼容接口设置'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _baseCtrl,
              decoration: const InputDecoration(
                labelText: 'HTTPS Base URL',
                hintText: 'https://api.openai.com/v1',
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
                labelText: 'API Key（系统安全存储）',
                hintText: 'sk-...',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            AiEndpointConfig(
              baseUrl: _baseCtrl.text.trim(),
              model: _modelCtrl.text.trim().isEmpty
                  ? 'gpt-4o-mini'
                  : _modelCtrl.text.trim(),
              apiKey: _keyCtrl.text.trim(),
            ),
          ),
          child: const Text('保存'),
        ),
      ],
    );
  }
}
