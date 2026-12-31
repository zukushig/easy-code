import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  String? _lastQuestion;
  String? _lastReply;
  bool _lastIsLive = false;
  String? _lastError;
  bool _sending = false;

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
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _editEndpointConfig() async {
    final baseCtrl = TextEditingController(text: widget.aiConfig.baseUrl);
    final modelCtrl = TextEditingController(text: widget.aiConfig.model);
    final keyCtrl = TextEditingController(text: widget.aiConfig.apiKey);
    final saved = await showDialog<AiEndpointConfig>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('OpenAI 兼容接口设置'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: baseCtrl,
                decoration: const InputDecoration(
                  labelText: 'HTTPS Base URL',
                  hintText: 'https://api.openai.com/v1',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: modelCtrl,
                decoration: const InputDecoration(
                  labelText: '模型名称',
                  hintText: 'gpt-4o-mini',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: keyCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'API Key（仅存本机）',
                  hintText: 'sk-...',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              AiEndpointConfig(
                baseUrl: baseCtrl.text.trim(),
                model: modelCtrl.text.trim().isEmpty
                    ? 'gpt-4o-mini'
                    : modelCtrl.text.trim(),
                apiKey: keyCtrl.text.trim(),
              ),
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    );
    baseCtrl.dispose();
    modelCtrl.dispose();
    keyCtrl.dispose();
    if (saved == null || widget.onSaveAiConfig == null) return;
    widget.onSaveAiConfig!(saved);
    widget.onShowToast(
      saved.isConfigured ? '已保存 AI 在线接口配置' : '已切换为离线上下文预览模式',
    );
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _sending) return;
    final selected = _topics.where((t) => _selectedIds.contains(t.id)).toList();
    setState(() {
      _sending = true;
      _lastQuestion = trimmed;
      _lastError = null;
      _controller.clear();
    });
    final reply = await AiChatService.ask(
      question: trimmed,
      selectedTopics: selected,
      config: widget.aiConfig,
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      _lastReply = reply.content;
      _lastIsLive = reply.isLive;
      _lastError = reply.errorMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final topics = _topics;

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
                  Text('显式上下文（${_selectedIds.length}）', style: textTheme.titleSmall),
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
                          child: const Text('清空', style: TextStyle(fontSize: 12)),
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
                          label: Text(topic.titleZh, style: const TextStyle(fontSize: 12)),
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
                    Text(
                      _lastIsLive ? '在线回复 · ${widget.aiConfig.model}' : '离线上下文预览回复',
                      style: textTheme.labelMedium,
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: _lastReply!));
                            widget.onShowToast('已复制回复');
                          },
                          child: const Text('复制', style: TextStyle(fontSize: 12)),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            _lastQuestion = null;
                            _lastReply = null;
                            _lastError = null;
                          }),
                          child: const Text('清空', style: TextStyle(fontSize: 12)),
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
                  style: textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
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
                onSubmitted: (v) => _send(v),
                decoration: const InputDecoration(
                  hintText: '输入问题（仅引用已选节点）',
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: (_sending || _controller.text.trim().isEmpty)
                  ? null
                  : () => _send(_controller.text),
              style: FilledButton.styleFrom(shape: const StadiumBorder()),
              child: Text(_sending ? '发送中' : '发送'),
            ),
          ],
        ),
      ],
    );
  }
}
