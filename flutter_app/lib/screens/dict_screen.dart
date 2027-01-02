import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../data/review_scheduler.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_inline_text.dart';
import '../widgets/ink_code_block.dart';
import '../widgets/ink_motion.dart';

enum _DictDefMode { both, zh, en }

class DictScreen extends StatefulWidget {
  const DictScreen({
    super.key,
    required this.bookmarkedTermIds,
    required this.onToggleBookmark,
    required this.onShowToast,
    this.terms,
    this.examples,
    this.topics,
    this.activePackTitle,
    this.onOpenExampleInWorkbench,
    this.onOpenTopicInLearn,
    this.onAskAiAboutTerm,
    this.aiConfigured = true,
    this.reviewStates = const {},
    this.onRateTermReview,
    this.externalOpenTermId,
    this.externalOpenTermToken = 0,
  });

  final Set<String> bookmarkedTermIds;
  final ValueChanged<String> onToggleBookmark;
  final ValueChanged<String> onShowToast;
  final List<TermItem>? terms;
  final List<CodeExample>? examples;
  final List<TopicItem>? topics;
  final String? activePackTitle;
  final ValueChanged<CodeExample>? onOpenExampleInWorkbench;
  final ValueChanged<String>? onOpenTopicInLearn;
  final ValueChanged<TermItem>? onAskAiAboutTerm;
  final bool aiConfigured;
  final Map<String, ReviewState> reviewStates;
  final void Function(String termId, ReviewGrade grade)? onRateTermReview;
  final String? externalOpenTermId;
  final int externalOpenTermToken;

  static final RegExp _tautologyDefPattern = RegExp(r'相关核心概念[：:]');

  /// 判断词条释义是否为空或模板化占位内容。
  static bool isPlaceholderDefinition(String rawDef) {
    final trimmed = rawDef.trim();
    return trimmed.isEmpty || _tautologyDefPattern.hasMatch(trimmed);
  }

  /// 过滤知识包中「XX相关核心概念：XX」一类模板化同义反复释义，诚实提示暂无正式释义。
  static String displayDefinition(String rawDef) {
    if (isPlaceholderDefinition(rawDef)) {
      return '暂无正式释义，可查看所属知识点或让 AI 讲透。';
    }
    return rawDef.trim();
  }

  @override
  State<DictScreen> createState() => _DictScreenState();
}

class _DictScreenState extends State<DictScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final List<String> _recentQueries = [];
  String _query = '';
  String _filter = 'all';
  bool _searchFocused = false;
  _DictDefMode _detailDefMode = _DictDefMode.both;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      if (mounted && _searchFocused != _searchFocus.hasFocus) {
        setState(() => _searchFocused = _searchFocus.hasFocus);
      }
    });
  }

  @override
  void didUpdateWidget(covariant DictScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.externalOpenTermToken != oldWidget.externalOpenTermToken &&
        widget.externalOpenTermId != null &&
        widget.externalOpenTermId!.trim().isNotEmpty) {
      final targetId = widget.externalOpenTermId!.trim();
      final source = widget.terms ?? SeedData.terms;
      TermItem? found;
      for (final t in source) {
        if (t.id == targetId) {
          found = t;
          break;
        }
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (found != null) {
          setState(() => _filter = 'all');
          _applyQuery(found.localizedName);
          _openTermSheet(found);
        } else {
          setState(() => _filter = 'all');
          _applyQuery(targetId);
          widget.onShowToast('该词条不在当前知识包中，已预填 ID 供检索');
        }
      });
    }
  }

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool recordRecent = false}) {
    final trimmed = value.trim();
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    setState(() {
      _query = value;
      if (recordRecent && trimmed.isNotEmpty) {
        _recentQueries.remove(trimmed);
        _recentQueries.insert(0, trimmed);
        if (_recentQueries.length > 6) {
          _recentQueries.removeLast();
        }
      }
    });
  }

  int _relevanceScore(TermItem term, String q) {
    final name = term.localizedName.toLowerCase();
    final canonical = term.displayName.toLowerCase();
    if (name == q || canonical == q) return 0;
    if (name.startsWith(q) || canonical.startsWith(q)) return 1;
    if (name.contains(q) || canonical.contains(q)) return 2;
    if (term.aliases.any((a) => a.toLowerCase() == q)) return 3;
    if (term.aliases.any((a) => a.toLowerCase().contains(q))) return 4;
    if (term.definitionEn.toLowerCase().contains(q)) return 5;
    return 6;
  }

  void _openTermSheet(TermItem term) {
    final allTerms = widget.terms ?? SeedData.terms;
    final allExamples = widget.examples ?? SeedData.examples;
    final allTopics = widget.topics ?? SeedData.topics;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => _TermDetailSheet(
        term: term,
        allTerms: allTerms,
        allExamples: allExamples,
        allTopics: allTopics,
        isBookmarked: widget.bookmarkedTermIds.contains(term.id),
        initialMode: _detailDefMode,
        onModeChanged: (m) => _detailDefMode = m,
        onToggleBookmark: () => widget.onToggleBookmark(term.id),
        reviewState: widget.reviewStates['term:${term.id}'],
        onRateReview: widget.onRateTermReview == null
            ? null
            : (grade) => widget.onRateTermReview!(term.id, grade),
        onShowToast: widget.onShowToast,
        onSelectRelatedTerm: (related) {
          Navigator.of(sheetCtx).pop();
          _openTermSheet(related);
        },
        onOpenExample: widget.onOpenExampleInWorkbench == null
            ? null
            : (ex) {
                Navigator.of(sheetCtx).pop();
                widget.onOpenExampleInWorkbench!(ex);
              },
        onOpenTopic: widget.onOpenTopicInLearn == null
            ? null
            : (topicId) {
                Navigator.of(sheetCtx).pop();
                widget.onOpenTopicInLearn!(topicId);
              },
        aiConfigured: widget.aiConfigured,
        onAskAi: widget.onAskAiAboutTerm == null
            ? null
            : () {
                Navigator.of(sheetCtx).pop();
                widget.onAskAiAboutTerm!(term);
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final q = _query.trim().toLowerCase();
    final sourceTerms = widget.terms ?? SeedData.terms;
    final hasTypes = sourceTerms.any((t) => t.termType.isNotEmpty);
    final hasConcept =
        sourceTerms.any((t) => t.termType.toLowerCase() == 'concept');
    final hasSyntax =
        sourceTerms.any((t) => t.termType.toLowerCase() == 'syntax');

    final terms = sourceTerms.where((term) {
      final matchFilter = switch (_filter) {
        'bookmarked' => widget.bookmarkedTermIds.contains(term.id),
        'concept' => term.termType.toLowerCase() == 'concept',
        'syntax' => term.termType.toLowerCase() == 'syntax',
        _ => true,
      };
      if (!matchFilter) return false;
      if (q.isEmpty) return true;
      return term.id.toLowerCase().contains(q) ||
          term.localizedName.toLowerCase().contains(q) ||
          term.displayName.toLowerCase().contains(q) ||
          term.definitionZh.toLowerCase().contains(q) ||
          term.definitionEn.toLowerCase().contains(q) ||
          term.aliases.any((a) => a.toLowerCase().contains(q));
    }).toList();

    if (q.isNotEmpty) {
      terms.sort((a, b) {
        final cmp = _relevanceScore(a, q).compareTo(_relevanceScore(b, q));
        return cmp != 0 ? cmp : a.localizedName.compareTo(b.localizedName);
      });
    }

    final showRecents =
        _recentQueries.isNotEmpty && (_searchFocused || _query.isNotEmpty);

    return CustomScrollView(
      physics: inkBounceScrollPhysics,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            InkWeaveTokens.groupedInset,
            16,
            InkWeaveTokens.groupedInset,
            12,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('词典', style: textTheme.displayLarge),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.activePackTitle ?? SeedData.activePackTitle} · ${terms.length} 条中英术语',
                        style: textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _query = v),
                  onSubmitted: (v) => _applyQuery(v, recordRecent: true),
                  decoration: InputDecoration(
                    hintText: '搜索中英术语、释义或别名',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18),
                            tooltip: '清除搜索',
                            onPressed: () => _applyQuery(''),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final item in [
                        ('all', '全部'),
                        if (hasTypes && hasConcept) ('concept', '概念'),
                        if (hasTypes && hasSyntax) ('syntax', '语法'),
                        (
                          'bookmarked',
                          '已收藏 (${widget.bookmarkedTermIds.length})'
                        ),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _CompactFilterButton(
                            label: item.$2,
                            selected: _filter == item.$1,
                            onTap: () => setState(() => _filter = item.$1),
                          ),
                        ),
                    ],
                  ),
                ),
                if (showRecents) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('最近：', style: textTheme.labelSmall),
                      for (final recent in _recentQueries)
                        InkWell(
                          onTap: () => _applyQuery(recent, recordRecent: true),
                          borderRadius:
                              BorderRadius.circular(InkWeaveTokens.radiusTag),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            child: Text(
                              recent,
                              style: textTheme.bodySmall?.copyWith(
                                color: scheme.tertiary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (terms.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              InkWeaveTokens.groupedInset,
              0,
              InkWeaveTokens.groupedInset,
              InkWeaveTokens.scrollBottomClearance,
            ),
            sliver: SliverToBoxAdapter(
              child: GroupedCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _filter == 'bookmarked'
                            ? '还没有收藏的术语，点击词条右侧书签即可加入。'
                            : '未找到匹配术语，请换个关键词重试。',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() => _filter = 'all');
                        _applyQuery('');
                      },
                      child: const Text('重置'),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              InkWeaveTokens.groupedInset,
              0,
              InkWeaveTokens.groupedInset,
              InkWeaveTokens.scrollBottomClearance,
            ),
            sliver: SliverList.builder(
              itemCount: terms.length,
              itemBuilder: (context, index) {
                final term = terms[index];
                final isFirst = index == 0;
                final isLast = index == terms.length - 1;
                final bookmarked = widget.bookmarkedTermIds.contains(term.id);
                final radius = BorderRadius.vertical(
                  top: isFirst
                      ? const Radius.circular(InkWeaveTokens.radiusLarge)
                      : Radius.zero,
                  bottom: isLast
                      ? const Radius.circular(InkWeaveTokens.radiusLarge)
                      : Radius.zero,
                );
                final borderColor = isDark
                    ? InkWeaveTokens.darkRimBottom
                    : scheme.outline.withValues(alpha: 0.32);
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: radius,
                    border: Border.all(
                      color: borderColor,
                      width: InkWeaveTokens.separatorWidth,
                    ),
                  ),
                  child: Column(
                    children: [
                      _TermListTile(
                        term: term,
                        query: q,
                        bookmarked: bookmarked,
                        isDark: isDark,
                        onTap: () => _openTermSheet(term),
                        onToggleBookmark: () =>
                            widget.onToggleBookmark(term.id),
                      ),
                      if (!isLast) const GroupedSeparator(),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _CompactFilterButton extends StatelessWidget {
  const _CompactFilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.primary : scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(InkWeaveTokens.radiusTag),
        side: BorderSide(
          color: selected
              ? Colors.transparent
              : scheme.outline.withValues(alpha: 0.38),
          width: InkWeaveTokens.separatorWidth,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(InkWeaveTokens.radiusTag),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? scheme.onPrimary : scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _TermListTile extends StatelessWidget {
  const _TermListTile({
    required this.term,
    required this.query,
    required this.bookmarked,
    required this.isDark,
    required this.onTap,
    required this.onToggleBookmark,
  });

  final TermItem term;
  final String query;
  final bool bookmarked;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final showCanonical = term.displayName.trim().isNotEmpty &&
        term.displayName.trim().toLowerCase() !=
            term.localizedName.trim().toLowerCase();
    final extraAliases = term.aliases
        .where((a) =>
            a.trim().isNotEmpty &&
            a.trim().toLowerCase() != term.localizedName.trim().toLowerCase() &&
            a.trim().toLowerCase() != term.displayName.trim().toLowerCase())
        .toList();

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 第一层：中文主词 + 轻量英文原词
                  Wrap(
                    spacing: 8,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _HighlightedText(
                        text: term.localizedName,
                        query: query,
                        isDark: isDark,
                        style: textTheme.titleMedium!.copyWith(fontSize: 16),
                      ),
                      if (showCanonical)
                        _HighlightedText(
                          text: term.displayName,
                          query: query,
                          isDark: isDark,
                          style: textTheme.bodySmall!.copyWith(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  // 第二层：微类型标签 + 中文释义（最多 2 行）
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (term.termTypeLabel.isNotEmpty) ...[
                        Container(
                          margin: const EdgeInsets.only(right: 6, top: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            DictScreen.isPlaceholderDefinition(term.definitionZh)
                                ? '${term.termTypeLabel} · 待补充'
                                : term.termTypeLabel,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                      Expanded(
                        child: _HighlightedText(
                          text: DictScreen.displayDefinition(term.definitionZh),
                          query: query,
                          isDark: isDark,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium!.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // 第三层：轻量别名文本（告别满屏药丸）
                  if (extraAliases.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      '又名：${extraAliases.take(4).join(' · ')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: onToggleBookmark,
              tooltip: bookmarked ? '取消收藏' : '收藏术语',
              constraints: const BoxConstraints(
                minWidth: InkWeaveTokens.minTouch,
                minHeight: InkWeaveTokens.minTouch,
              ),
              icon: Icon(
                bookmarked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                size: 20,
                color: bookmarked ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.query,
    required this.isDark,
    required this.style,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final String query;
  final bool isDark;
  final TextStyle style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow);
    }
    final lower = text.toLowerCase();
    final idx = lower.indexOf(query);
    if (idx < 0) {
      return Text(text, style: style, maxLines: maxLines, overflow: overflow);
    }
    final bg = isDark
        ? InkWeaveTokens.darkSearchHighlight
        : InkWeaveTokens.lightSearchHighlight;
    final spans = <TextSpan>[];
    var cursor = 0;
    while (cursor < text.length) {
      final hit = lower.indexOf(query, cursor);
      if (hit < 0) {
        spans.add(TextSpan(text: text.substring(cursor)));
        break;
      }
      if (hit > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, hit)));
      }
      spans.add(
        TextSpan(
          text: text.substring(hit, hit + query.length),
          style: TextStyle(
            backgroundColor: bg,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
      cursor = hit + query.length;
    }
    return RichText(
      maxLines: maxLines,
      overflow: overflow ?? TextOverflow.clip,
      text: TextSpan(style: style, children: spans),
    );
  }
}

class _TermDetailSheet extends StatefulWidget {
  const _TermDetailSheet({
    required this.term,
    required this.allTerms,
    required this.allExamples,
    required this.allTopics,
    required this.isBookmarked,
    required this.initialMode,
    required this.onModeChanged,
    required this.onToggleBookmark,
    required this.onShowToast,
    required this.onSelectRelatedTerm,
    this.reviewState,
    this.onRateReview,
    this.onOpenExample,
    this.onOpenTopic,
    this.onAskAi,
    this.aiConfigured = true,
  });

  final TermItem term;
  final List<TermItem> allTerms;
  final List<CodeExample> allExamples;
  final List<TopicItem> allTopics;
  final bool isBookmarked;
  final _DictDefMode initialMode;
  final ValueChanged<_DictDefMode> onModeChanged;
  final VoidCallback onToggleBookmark;
  final ReviewState? reviewState;
  final ValueChanged<ReviewGrade>? onRateReview;
  final ValueChanged<String> onShowToast;
  final ValueChanged<TermItem> onSelectRelatedTerm;
  final ValueChanged<CodeExample>? onOpenExample;
  final ValueChanged<String>? onOpenTopic;
  final VoidCallback? onAskAi;
  final bool aiConfigured;

  @override
  State<_TermDetailSheet> createState() => _TermDetailSheetState();
}

class _TermDetailSheetState extends State<_TermDetailSheet> {
  late bool _bookmarked;
  late _DictDefMode _mode;
  ReviewState? _reviewState;
  ReviewGrade? _lastGrade;

  @override
  void initState() {
    super.initState();
    _bookmarked = widget.isBookmarked;
    _mode = widget.initialMode;
    _reviewState = widget.reviewState;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final term = widget.term;
    final hasEn = term.definitionEn.trim().isNotEmpty;

    final relatedExamples = [
      for (final id in term.exampleIds)
        ...widget.allExamples.where((e) => e.id == id),
    ];
    final relatedTerms = [
      for (final id in term.relatedTermIds)
        ...widget.allTerms.where((t) => t.id == id && t.id != term.id),
    ];
    final relatedTopics = [
      for (final id in term.topicIds)
        ...widget.allTopics.where((t) => t.id == id),
    ];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (term.termTypeLabel.isNotEmpty) ...[
                            Text(
                              term.termTypeLabel,
                              style: textTheme.labelSmall,
                            ),
                            const SizedBox(height: 2),
                          ],
                          Text(
                            term.localizedName,
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 24,
                            ),
                          ),
                          if (term.displayName.trim().isNotEmpty &&
                              term.displayName.trim().toLowerCase() !=
                                  term.localizedName.trim().toLowerCase())
                            Text(
                              term.displayName,
                              style: textTheme.bodyMedium?.copyWith(
                                fontFamily: 'monospace',
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: '复制释义',
                      onPressed: () {
                        final text = hasEn
                            ? '${term.localizedName} (${term.displayName})\n${term.definitionZh}\n${term.definitionEn}'
                            : '${term.localizedName}：${term.definitionZh}';
                        Clipboard.setData(ClipboardData(text: text));
                        widget.onShowToast('已复制词条释义');
                      },
                      icon: const Icon(Icons.content_copy_rounded, size: 20),
                    ),
                    IconButton(
                      tooltip: _bookmarked ? '取消收藏' : '收藏术语',
                      onPressed: () {
                        setState(() => _bookmarked = !_bookmarked);
                        widget.onToggleBookmark();
                      },
                      icon: Icon(
                        _bookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        size: 22,
                      ),
                    ),
                  ],
                ),
                if (hasEn) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SegmentedButton<_DictDefMode>(
                      segments: const [
                        ButtonSegment(
                          value: _DictDefMode.both,
                          label: Text('双语'),
                        ),
                        ButtonSegment(
                          value: _DictDefMode.zh,
                          label: Text('中文'),
                        ),
                        ButtonSegment(
                          value: _DictDefMode.en,
                          label: Text('EN'),
                        ),
                      ],
                      selected: {_mode},
                      showSelectedIcon: false,
                      onSelectionChanged: (next) {
                        setState(() => _mode = next.first);
                        widget.onModeChanged(_mode);
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                if (_mode != _DictDefMode.en)
                  SelectionArea(
                    child: InkInlineText(
                      DictScreen.displayDefinition(term.definitionZh),
                      style: textTheme.bodyLarge?.copyWith(height: 1.55),
                    ),
                  ),
                if (hasEn && _mode == _DictDefMode.both)
                  const SizedBox(height: 10),
                if (hasEn && _mode != _DictDefMode.zh)
                  SelectionArea(
                    child: InkInlineText(
                      term.definitionEn,
                      style: textTheme.bodyMedium?.copyWith(
                        height: 1.55,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (term.aliases.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    '别名：${term.aliases.join(' · ')}',
                    style: textTheme.bodySmall,
                  ),
                ],
                if (relatedExamples.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('关联示例', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  for (final ex in relatedExamples) ...[
                    Text(
                      ex.titleZh,
                      style: textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    InkCodeBlock(
                      code: ex.code,
                      language: 'python',
                      onCopied: () => widget.onShowToast('已复制示例代码'),
                      onOpenInWorkbench: widget.onOpenExample == null
                          ? null
                          : () => widget.onOpenExample!(ex),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
                if (relatedTerms.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text('关联术语', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final rt in relatedTerms)
                        ActionChip(
                          label: Text(rt.localizedName),
                          onPressed: () => widget.onSelectRelatedTerm(rt),
                        ),
                    ],
                  ),
                ],
                if (relatedTopics.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('所属知识节点', style: textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tp in relatedTopics)
                        ActionChip(
                          avatar: const Icon(Icons.menu_book_rounded, size: 15),
                          label: Text(tp.titleZh),
                          onPressed: widget.onOpenTopic == null
                              ? null
                              : () => widget.onOpenTopic!(tp.id),
                        ),
                    ],
                  ),
                ],
                if (widget.onRateReview != null) ...[
                  const SizedBox(height: 18),
                  Text('复习节奏', style: textTheme.titleSmall),
                  if (DictScreen.isPlaceholderDefinition(term.definitionZh)) ...[
                    const SizedBox(height: 4),
                    Text(
                      '当前词条待补充正式释义，建议先查看所属知识点或 AI 讲解后再评分。',
                      style: textTheme.labelSmall,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Builder(
                    builder: (_) {
                      final previews = ReviewScheduler.previewIntervals(
                        topicId: 'term:${term.id}',
                        previous: _reviewState,
                      );
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final g in const [
                            (ReviewGrade.again, '重学'),
                            (ReviewGrade.hard, '困难'),
                            (ReviewGrade.good, '良好'),
                            (ReviewGrade.easy, '简单'),
                          ])
                            OutlinedButton(
                              onPressed: () {
                                final next = ReviewScheduler.schedule(
                                  topicId: 'term:${term.id}',
                                  grade: g.$1,
                                  previous: _reviewState,
                                );
                                setState(() {
                                  _reviewState = next;
                                  _lastGrade = g.$1;
                                });
                                widget.onRateReview!(g.$1);
                                widget.onShowToast(
                                  '已记录「${term.localizedName}」· ${g.$2}',
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                backgroundColor: _lastGrade == g.$1
                                    ? scheme.primary
                                    : scheme.surface,
                                foregroundColor: _lastGrade == g.$1
                                    ? scheme.onPrimary
                                    : scheme.onSurface,
                                side: BorderSide(
                                  color: _lastGrade == g.$1
                                      ? Colors.transparent
                                      : scheme.outlineVariant,
                                ),
                                minimumSize: const Size(
                                  InkWeaveTokens.minTouch,
                                  InkWeaveTokens.minTouch,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    InkWeaveTokens.radiusSmall,
                                  ),
                                ),
                              ),
                              child: Text(
                                _lastGrade == g.$1
                                    ? '✓ ${g.$2}'
                                    : '${g.$2} · ${previews[g.$1] ?? ''}',
                                style: textTheme.labelMedium?.copyWith(
                                  color: _lastGrade == g.$1
                                      ? scheme.onPrimary
                                      : scheme.onSurface,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  if (_lastGrade != null && _reviewState != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '已记录评分 · 下次复习：${ReviewScheduler.formatInterval(_reviewState!)}后',
                      style: textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ],
                if (widget.onAskAi != null) ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: widget.onAskAi,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, InkWeaveTokens.minTouch),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 18,
                      ),
                      label: Text(
                        widget.aiConfigured
                            ? '让 AI 用例子讲透这个术语'
                            : '尚未连接模型 · 点此前往 AI 页配置',
                      ),
                    ),
                  ),
                ],
                if (term.reviewStatus == 'aiDraft') ...[
                  const SizedBox(height: 14),
                  Text(
                    '注：此词条为草稿内容，待人工复核。',
                    style: textTheme.labelSmall,
                  ),
                ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
