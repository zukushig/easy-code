import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/bundled_assets.dart';
import '../data/github_easy_code_repo.dart';
import '../data/local_store.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_inline_text.dart';
import '../widgets/ink_motion.dart';
import '../widgets/text_input_dialog.dart';

class TechHotspotsScreen extends StatefulWidget {
  const TechHotspotsScreen({
    super.key,
    this.store,
    this.onAskAiAboutHotspot,
    this.onOpenPack,
    this.topicNotes = const {},
    this.onSaveNote,
  });

  final LocalStore? store;
  final ValueChanged<TechHotspotItem>? onAskAiAboutHotspot;
  final ValueChanged<String>? onOpenPack;
  final Map<String, String> topicNotes;
  final void Function(String noteKey, String note)? onSaveNote;

  @override
  State<TechHotspotsScreen> createState() => _TechHotspotsScreenState();
}

class _TechHotspotsScreenState extends State<TechHotspotsScreen> {
  List<TechHotspotItem> _items = SeedData.offlineHotspots;
  late final Map<String, String> _notes = Map<String, String>.from(
    widget.topicNotes.isNotEmpty
        ? widget.topicNotes
        : (widget.store?.topicNotes ?? const {}),
  );

  List<MapEntry<String, String>> get _hotspotNotes => _notes.entries
      .where((e) => e.key.startsWith('hotspot:') && e.value.trim().isNotEmpty)
      .toList()
    ..sort((a, b) => a.key.compareTo(b.key));

  @override
  void didUpdateWidget(covariant TechHotspotsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.topicNotes != oldWidget.topicNotes &&
        widget.topicNotes.isNotEmpty) {
      setState(() {
        _notes
          ..clear()
          ..addAll(widget.topicNotes);
      });
    }
  }

  void _saveNoteLocal(String key, String value) {
    final trimmed = value.trim();
    setState(() {
      if (trimmed.isEmpty) {
        _notes.remove(key);
      } else {
        _notes[key] = trimmed;
      }
    });
    widget.onSaveNote?.call(key, trimmed);
    if (widget.onSaveNote == null) {
      widget.store?.setTopicNotes(_notes);
    }
  }

  void _openHotspotNotesSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final entries = _hotspotNotes;
          final scheme = Theme.of(ctx).colorScheme;
          final textTheme = Theme.of(ctx).textTheme;
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.78,
            ),
            decoration: BoxDecoration(
              color: Theme.of(ctx).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(InkWeaveTokens.radiusLarge),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '热点学习笔记（${entries.length}）',
                          style: textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: '关闭',
                        onPressed: () => Navigator.of(ctx).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                if (entries.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    child: Text(
                      '暂无已保存的热点笔记。打开任意热点并点击「存为学习笔记」即可归档。',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, idx) {
                        final entry = entries[idx];
                        return GroupedCard(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SelectableText(
                                entry.value,
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () async {
                                      await Clipboard.setData(
                                        ClipboardData(text: entry.value),
                                      );
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          behavior: SnackBarBehavior.floating,
                                          content: Text('已复制热点笔记'),
                                        ),
                                      );
                                    },
                                    child: const Text('复制'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final edited = await showDialog<String>(
                                        context: ctx,
                                        builder: (_) => TextInputDialog(
                                          title: '编辑热点笔记',
                                          hintText: '输入笔记内容…',
                                          initialValue: entry.value,
                                          maxLines: 6,
                                          confirmLabel: '保存',
                                        ),
                                      );
                                      if (edited == null) return;
                                      _saveNoteLocal(entry.key, edited);
                                      setSheetState(() {});
                                    },
                                    child: const Text('编辑'),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final confirmed = await showDialog<bool>(
                                        context: ctx,
                                        builder: (dCtx) => AlertDialog(
                                          title: const Text('删除热点笔记？'),
                                          content: const Text('删除后无法恢复。'),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(dCtx, false),
                                              child: const Text('取消'),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(dCtx, true),
                                              style: TextButton.styleFrom(
                                                foregroundColor: scheme.error,
                                              ),
                                              child: const Text('删除'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirmed != true) return;
                                      _saveNoteLocal(entry.key, '');
                                      if (ctx.mounted) setSheetState(() {});
                                    },
                                    style: TextButton.styleFrom(
                                      foregroundColor: scheme.error,
                                    ),
                                    child: const Text('删除'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
  Map<String, String> _packTitleById = const {};
  final TextEditingController _searchController = TextEditingController();
  Set<String> _bookmarkedIds = {};
  Set<String> _readIds = {};
  String _selectedCategory = 'all';
  String _searchQuery = '';
  bool _onlyBookmarked = false;
  bool _onlyUnread = false;
  String _syncModeLabel = 'offline-curated';
  String _lastSyncedAtLabel = '本地离线精选';

  String _nowClock() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
  String _etag = '';
  String? _errorMessage;
  bool _isRefreshing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadPackTitleIndex();
    final s = widget.store;
    if (s == null) return;
    _etag = s.hotspotsEtag;
    _bookmarkedIds = s.bookmarkedHotspotIds;
    _readIds = s.readHotspotIds;
    final raw = s.cachedHotspotsJson;
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        final cached = decoded
            .whereType<Map<String, dynamic>>()
            .map(TechHotspotItem.fromJson)
            .where((item) => GitHubEasyCodeRepo.isSafeHttpsUrl(item.url))
            .toList();
        if (cached.isNotEmpty) {
          _items = cached;
          _syncModeLabel = 'offline-cached';
          _lastSyncedAtLabel = '已加载本地缓存';
          return;
        }
      } catch (_) {
        // 忽略损坏缓存，继续回退内置热点
      }
    }
    _loadBundledHotspots();
  }

  Future<void> _loadPackTitleIndex() async {
    final entries = await BundledAssets.loadCatalogIndex();
    if (!mounted || entries.isEmpty) return;
    setState(() {
      _packTitleById = {for (final e in entries) e.packId: e.titleZh};
    });
  }

  Future<void> _loadBundledHotspots() async {
    final bundled = await BundledAssets.loadOfflineHotspots();
    if (!mounted || bundled.isEmpty || _syncModeLabel == 'github-live') return;
    setState(() {
      _items = bundled;
      _syncModeLabel = 'bundled-curated';
      _lastSyncedAtLabel = '内置精选热点';
    });
  }

  Future<void> _refresh() async {
    if (_isRefreshing) return;
    setState(() {
      _isRefreshing = true;
      _errorMessage = null;
    });
    final result = await GitHubEasyCodeRepo.fetchTechHotspots(
      currentEtag: _etag,
    );
    if (!mounted) return;
    setState(() {
      _isRefreshing = false;
      switch (result.status) {
        case HotspotFetchStatus.updated:
          if (result.items.isEmpty) {
            _lastSyncedAtLabel = '同步于 ${_nowClock()}';
            _errorMessage = '远端热点列表为空，已保留当前内容';
            break;
          }
          _items = result.items;
          _etag = result.etag;
          _syncModeLabel = result.modeLabel;
          _lastSyncedAtLabel = '同步于 ${_nowClock()}';
          _errorMessage = null;
          widget.store?.setHotspotsEtag(result.etag);
          widget.store?.setCachedHotspotsJson(
            jsonEncode([for (final item in result.items) item.toJson()]),
          );
        case HotspotFetchStatus.notModified:
          _lastSyncedAtLabel = '已是最新 · ${_nowClock()}';
          _errorMessage = null;
        case HotspotFetchStatus.fallback:
          _syncModeLabel = result.modeLabel;
          _errorMessage = result.errorMessage;
      }
    });
  }

  Future<void> _openUrl(String url) async {
    if (!GitHubEasyCodeRepo.isSafeHttpsUrl(url)) return;
    var ok = false;
    try {
      ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      ok = false;
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('无法打开系统浏览器')),
      );
    }
  }

  String _humanSyncLabel(String mode) => switch (mode) {
        'github-live' => '在线同步',
        'offline-cached' => '本地缓存',
        'bundled-curated' => '内置精选',
        'offline-fallback' => '离线快照',
        _ => '离线精选',
      };

  String _categoryLabel(String cat) => switch (cat) {
        'all' => '全部',
        'ai' => 'AI',
        'systems' => '系统',
        'databases' => '数据库',
        'devtools' => '工程',
        'security' => '安全',
        'algorithms' => '算法',
        _ => cat,
      };

  String _packLabel(String id) {
    final mapped = _packTitleById[id];
    if (mapped != null && mapped.isNotEmpty) return mapped;
    final parts = id.split('.');
    return parts.length > 1 ? parts.sublist(1).join('.') : id;
  }

  void _openReaderSheet(TechHotspotItem item) {
    if (!_readIds.contains(item.id)) {
      setState(() => _readIds.add(item.id));
      widget.store?.setReadHotspotIds(_readIds);
    }
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.82,
        ),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(InkWeaveTokens.radiusLarge),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                children: [
                  Text(
                    '${item.source} · ${item.publishedAt.length >= 10 ? item.publishedAt.substring(0, 10) : item.publishedAt}',
                    style: textTheme.labelSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title,
                    style: textTheme.titleLarge?.copyWith(height: 1.35),
                  ),
                  const SizedBox(height: 14),
                  SelectionArea(
                    child: InkInlineText(
                      item.summary,
                      style: textTheme.bodyLarge?.copyWith(height: 1.65),
                    ),
                  ),
                  if (item.matchedPackIds.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text('关联知识包', style: textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final id in item.matchedPackIds.take(4))
                          InkWell(
                            borderRadius: BorderRadius.circular(
                              InkWeaveTokens.radiusTag,
                            ),
                            onTap: () {
                              if (widget.onOpenPack != null) {
                                Navigator.of(sheetCtx).pop();
                                widget.onOpenPack!(id);
                                return;
                              }
                              final label = _packLabel(id);
                              Clipboard.setData(ClipboardData(text: id));
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('已复制知识包 ID：「$label」($id)'),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(
                                  InkWeaveTokens.radiusTag,
                                ),
                              ),
                              child: Text(
                                _packLabel(id),
                                style: textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 22),
                  if (widget.onAskAiAboutHotspot != null) ...[
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.of(sheetCtx).pop();
                          widget.onAskAiAboutHotspot!(item);
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, InkWeaveTokens.minTouch),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                        ),
                        label: const Text('让 AI 用白话拆解这篇热点'),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (widget.onSaveNote != null || widget.store != null) ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final noteKey = 'hotspot:${item.id}';
                          final existing = _notes[noteKey];
                          if (existing != null && existing.trim().isNotEmpty) {
                            final edited = await showDialog<String>(
                              context: context,
                              builder: (_) => TextInputDialog(
                                title: '编辑热点笔记',
                                hintText: '输入笔记内容…',
                                initialValue: existing,
                                maxLines: 6,
                                confirmLabel: '保存',
                              ),
                            );
                            if (edited == null) return;
                            _saveNoteLocal(noteKey, edited);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                content: Text(
                                  edited.trim().isEmpty
                                      ? '已删除该热点笔记'
                                      : '已更新热点笔记',
                                ),
                              ),
                            );
                            return;
                          }
                          final note = [
                            '【热点笔记】${item.title}',
                            '来源：${item.source}（${item.publishedAt}）',
                            if (item.summary.trim().isNotEmpty)
                              '摘要：${item.summary.trim()}',
                            if (item.url.trim().isNotEmpty)
                              '链接：${item.url.trim()}',
                          ].join('\n');
                          _saveNoteLocal(noteKey, note);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              behavior: SnackBarBehavior.floating,
                              content: Text('已保存为学习笔记（随 JSON 备份导出）'),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, InkWeaveTokens.minTouch),
                          shape: const StadiumBorder(),
                        ),
                        icon: Icon(
                          (_notes['hotspot:${item.id}'] ?? '').trim().isNotEmpty
                              ? Icons.edit_note_rounded
                              : Icons.note_add_outlined,
                          size: 17,
                        ),
                        label: Text(
                          (_notes['hotspot:${item.id}'] ?? '').trim().isNotEmpty
                              ? '查看 / 编辑笔记'
                              : '存为学习笔记',
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (GitHubEasyCodeRepo.isSafeHttpsUrl(item.url))
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _openUrl(item.url),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, InkWeaveTokens.minTouch),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.open_in_new, size: 17),
                        label: const Text('打开原文链接'),
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '暂无可用原文链接（仅保留本地摘要）',
                        style: textTheme.labelSmall,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final categories = [
      'all',
      ...(_items.map((e) => e.category).toSet().toList()..sort()),
    ];
    final q = _searchQuery.trim().toLowerCase();
    final unreadCount = _items.where((e) => !_readIds.contains(e.id)).length;
    final visible = _items.where((e) {
      if (_onlyBookmarked && !_bookmarkedIds.contains(e.id)) return false;
      if (_onlyUnread && _readIds.contains(e.id)) return false;
      if (_selectedCategory != 'all' && e.category != _selectedCategory) {
        return false;
      }
      if (q.isNotEmpty) {
        final haystack = [
          e.title,
          e.summary,
          e.source,
          ...e.matchedPackIds.map(_packLabel),
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('科技热点'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: '已保存热点笔记（${_hotspotNotes.length}）',
            onPressed: _openHotspotNotesSheet,
            icon: Badge.count(
              count: _hotspotNotes.length,
              isLabelVisible: _hotspotNotes.isNotEmpty,
              child: const Icon(Icons.sticky_note_2_outlined),
            ),
          ),
          IconButton(
            tooltip: _isRefreshing ? '刷新中…' : '刷新',
            onPressed: _isRefreshing ? null : _refresh,
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: inkBounceScrollPhysics,
          padding: const EdgeInsets.fromLTRB(
            InkWeaveTokens.groupedInset,
            8,
            InkWeaveTokens.groupedInset,
            32,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                '${_humanSyncLabel(_syncModeLabel)} · $_lastSyncedAtLabel · ${visible.length} 条',
                style: textTheme.bodySmall,
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              GroupedCard(
                color: scheme.surfaceContainerHighest,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 22,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(_errorMessage!, style: textTheme.bodySmall),
                    ),
                    TextButton(
                      onPressed: _isRefreshing ? null : _refresh,
                      child: const Text('重试'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 10),
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: '搜索标题、摘要、来源或知识包',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: '清空搜索',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                isDense: true,
                filled: true,
                fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(InkWeaveTokens.radiusSmall),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final cat in categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: _selectedCategory == cat,
                        label: Text(_categoryLabel(cat)),
                        onSelected: (_) =>
                            setState(() => _selectedCategory = cat),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: _onlyUnread,
                      label: Text('未读 ($unreadCount)'),
                      onSelected: (v) => setState(() => _onlyUnread = v),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: _onlyBookmarked,
                      label: Text('仅收藏 (${_bookmarkedIds.length})'),
                      onSelected: (v) => setState(() => _onlyBookmarked = v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (visible.isEmpty)
              GroupedCard(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _searchQuery.trim().isNotEmpty
                      ? '未找到匹配「${_searchQuery.trim()}」的热点。'
                      : _onlyUnread
                          ? '已读完全部热点。'
                          : _onlyBookmarked
                              ? '暂无收藏热点，点卡片右上角书签即可收藏。'
                              : '当前分类暂无热点。',
                  style: textTheme.bodyMedium,
                ),
              )
            else
              for (final item in visible) ...[
                GroupedCard(
                  onTap: () => _openReaderSheet(item),
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (!_readIds.contains(item.id)) ...[
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: scheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    Expanded(
                                      child: Text(
                                        '${item.source} · ${item.publishedAt.length >= 10 ? item.publishedAt.substring(0, 10) : item.publishedAt}${GitHubEasyCodeRepo.isSafeHttpsUrl(item.url) ? '' : ' · 无原文'}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.labelSmall,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(item.title, style: textTheme.titleSmall),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: _bookmarkedIds.contains(item.id)
                                ? '取消收藏'
                                : '收藏热点',
                            constraints: const BoxConstraints(
                              minWidth: InkWeaveTokens.minTouch,
                              minHeight: InkWeaveTokens.minTouch,
                            ),
                            onPressed: () {
                              setState(() {
                                if (!_bookmarkedIds.remove(item.id)) {
                                  _bookmarkedIds.add(item.id);
                                }
                              });
                              widget.store
                                  ?.setBookmarkedHotspotIds(_bookmarkedIds);
                            },
                            icon: Icon(
                              _bookmarkedIds.contains(item.id)
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SelectionArea(
                          child: InkInlineText(
                            item.summary,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ),
                      if (item.matchedPackIds.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  () {
                                    final names = item.matchedPackIds
                                        .take(2)
                                        .map(_packLabel)
                                        .join('、');
                                    final rest = item.matchedPackIds.length - 2;
                                    return rest > 0
                                        ? '相关：$names +$rest'
                                        : '相关：$names';
                                  }(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: scheme.tertiary,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }
}
