import '../data/bundled_assets.dart';
import 'package:material_ui/material_ui.dart';
import '../data/review_scheduler.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../models/lesson_v2_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
import '../widgets/ink_inline_text.dart';
import '../widgets/ink_heatmap_card.dart';
import '../widgets/review_queue_sheet.dart';
import '../widgets/ink_motion.dart';
import '../widgets/knowledge_cloud_view.dart';
import '../widgets/text_input_dialog.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({
    super.key,
    required this.masteredIds,
    required this.bookmarkedIds,
    required this.dailyGoal,
    required this.onToggleMastered,
    required this.onToggleBookmark,
    required this.onOpenHotspots,
    required this.onOpenCatalog,
    required this.onShowToast,
    this.topics,
    this.terms,
    this.activePackTitle,
    this.topicNotes = const {},
    this.onSaveNote,
    this.edges = const [],
    this.reviewStates = const {},
    this.onRateReview,
    this.lessonsByTopicId = const {},
    this.onOpenLesson,
    this.onOpenDictTab,
    this.externalFocusedTopicId,
    this.externalFocusToken = 0,
    this.reduceMotion = false,
  });

  final Set<String> masteredIds;
  final Set<String> bookmarkedIds;
  final int dailyGoal;
  final ValueChanged<String> onToggleMastered;
  final ValueChanged<String> onToggleBookmark;
  final VoidCallback onOpenHotspots;
  final VoidCallback onOpenCatalog;
  final ValueChanged<String> onShowToast;
  final List<TopicItem>? topics;
  final List<TermItem>? terms;
  final String? activePackTitle;
  final Map<String, String> topicNotes;
  final void Function(String topicId, String note)? onSaveNote;
  final List<PackEdge> edges;
  final Map<String, ReviewState> reviewStates;
  final void Function(String topicId, ReviewGrade grade)? onRateReview;
  final Map<String, LessonV2> lessonsByTopicId;
  final ValueChanged<LessonV2>? onOpenLesson;
  final ValueChanged<String>? onOpenDictTab;
  final String? externalFocusedTopicId;
  final int externalFocusToken;
  final bool reduceMotion;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final Set<String> _flippedIds = {};
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _topicKeys = {};
  final GlobalKey _topicHeaderKey = GlobalKey();
  String _query = '';
  String _filter = 'all';
  String? _focusedTopicId;
  int _tipIndex = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.externalFocusedTopicId;
    if (initial != null) {
      _focusedTopicId = initial;
      _flippedIds.add(initial);
      _scheduleRevealTopic(initial);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LearnScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final target = widget.externalFocusedTopicId;
    if (widget.externalFocusToken != oldWidget.externalFocusToken &&
        target != null) {
      _focusedTopicId = target;
      _flippedIds.add(target);
      _filter = 'all';
      _query = '';
      _searchController.clear();
      _scheduleRevealTopic(target);
    }
  }

  void _scheduleRevealTopic(String id) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final topics = widget.topics ?? SeedData.topics;
      final index = topics.indexWhere((t) => t.id == id);
      if (index < 0 || !_scrollController.hasClients) return;
      final pos = _scrollController.position;
      final headerBox =
          _topicHeaderKey.currentContext?.findRenderObject() as RenderBox?;
      final headerOffset = headerBox != null && headerBox.hasSize
          ? headerBox.localToGlobal(Offset.zero).dy + pos.pixels
          : 560.0;
      final approx =
          (headerOffset + index * 116.0).clamp(0.0, pos.maxScrollExtent);
      if ((pos.pixels - approx).abs() > 160) {
        _scrollController.jumpTo(approx);
        await Future<void>.delayed(Duration.zero);
      }
      if (!mounted) return;
      final ctx = _topicKeys[id]?.currentContext;
      if (ctx != null && ctx.mounted) {
        final noMotion = widget.reduceMotion ||
            (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
        Scrollable.ensureVisible(
          ctx,
          duration: noMotion
              ? Duration.zero
              : InkWeaveTokens.microDuration,
          alignment: 0.15,
        );
      }
    });
  }

  Future<void> _editNote(TopicItem topic) async {
    final saved = await showDialog<String>(
      context: context,
      builder: (_) => TextInputDialog(
        title: '节点笔记 · ${topic.titleZh}',
        hintText: '写下自己的类比、易错点或面试追问（留空即清除）',
        confirmLabel: '保存',
        initialValue: widget.topicNotes[topic.id] ?? '',
        maxLines: 4,
      ),
    );
    if (saved == null || widget.onSaveNote == null) return;
    widget.onSaveNote!(topic.id, saved);
    widget.onShowToast(
      saved.trim().isEmpty
          ? '已清除「${topic.titleZh}」笔记'
          : '已保存「${topic.titleZh}」笔记',
    );
  }

  String _mascotMessage({
    required int dueCount,
    required int masteredInPack,
    required int totalCount,
  }) {
    final tips = [
      if (dueCount > 0)
        '当前知识包有 $dueCount 个节点待复习，可切到「待复习」优先巩固。'
      else
        '当前知识包暂无到期节点；跨包待复习可在「学习节律」查看。',
      '先预测代码输出再运行验证，比直接看答案记得更牢。',
      if (widget.lessonsByTopicId.isNotEmpty)
        '翻开节点卡片可进入 5 步微课或记录个人笔记。'
      else
        '当前已掌握 $masteredInPack / $totalCount，可随时在云图切换关联节点。',
    ];
    return tips[_tipIndex % tips.length];
  }

  void _openKnowledgeCloudPage(List<TopicItem> topics) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => StatefulBuilder(
          builder: (ctx, setSubState) => Scaffold(
            appBar: AppBar(title: const Text('知识云图 · 依赖路径')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(
                InkWeaveTokens.groupedInset,
                16,
                InkWeaveTokens.groupedInset,
                32,
              ),
              children: [
                KnowledgeCloudView(
                  topics: topics,
                  edges: widget.edges,
                  focusedId: _focusedTopicId,
                  masteredIds: widget.masteredIds,
                  dueIds: widget.reviewStates.values
                      .where((s) => s.isDue(DateTime.now().toUtc()))
                      .map((s) => s.topicId)
                      .toSet(),
                  onOpenLesson: widget.onOpenLesson == null
                      ? null
                      : (topic) {
                          final lesson = widget.lessonsByTopicId[topic.id];
                          if (lesson != null) {
                            widget.onOpenLesson!(lesson);
                          } else {
                            widget.onShowToast(
                              '「${topic.titleZh}」暂未挂载微课，可翻转卡片自测',
                            );
                          }
                        },
                  onSelectTopic: (id) {
                    setState(() => _focusedTopicId = id);
                    setSubState(() {});
                    final hit = topics.where((t) => t.id == id);
                    if (hit.isNotEmpty) {
                      widget.onShowToast('已聚焦「${hit.first.titleZh}」');
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openLearningRhythmPage(List<TopicItem> topics) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => Scaffold(
          appBar: AppBar(title: const Text('学习节律')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              InkWeaveTokens.groupedInset,
              16,
              InkWeaveTokens.groupedInset,
              32,
            ),
            children: [
              InkHeatmapCard(
                reviewStates: widget.reviewStates,
                onTapDueFilter: () => ReviewQueueSheet.show(
                  routeContext,
                  reviewStates: widget.reviewStates,
                  currentTopics: topics,
                  lessonsByTopicId: widget.lessonsByTopicId,
                  onFocusTopic: (id) {
                    setState(() => _focusedTopicId = id);
                    Navigator.of(routeContext).pop();
                    final hit = topics.where((t) => t.id == id);
                    if (hit.isNotEmpty) {
                      widget.onShowToast('已聚焦「${hit.first.titleZh}」');
                    }
                  },
                  onOpenLesson: widget.onOpenLesson,
                  currentTerms: widget.terms ?? SeedData.terms,
                  onOpenTermReview: widget.onOpenDictTab,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final topics = widget.topics ?? SeedData.topics;
    final packTitle = widget.activePackTitle ?? SeedData.activePackTitle;
    final q = _query.trim().toLowerCase();
    final now = DateTime.now().toUtc();
    final packTopicIds = topics.map((t) => t.id).toSet();
    final dueIds = ReviewScheduler.dueTopicIds(widget.reviewStates, now: now)
        .where(packTopicIds.contains)
        .toSet();
    final hasAdvanced = topics.any((t) => t.difficulty == 'advanced');
    final filtered = topics.where((t) {
      final matchFilter = switch (_filter) {
        'due' => dueIds.contains(t.id),
        'bookmarked' => widget.bookmarkedIds.contains(t.id),
        'unmastered' => !widget.masteredIds.contains(t.id),
        'beginner' => t.difficulty == 'beginner',
        'intermediate' => t.difficulty == 'intermediate',
        'advanced' => t.difficulty == 'advanced',
        _ => true,
      };
      final matchQuery = q.isEmpty ||
          t.titleZh.toLowerCase().contains(q) ||
          t.summaryZh.toLowerCase().contains(q);
      return matchFilter && matchQuery;
    }).toList();

    final masteredInPack =
        topics.where((t) => widget.masteredIds.contains(t.id)).length;
    final progress = topics.isEmpty ? 0.0 : masteredInPack / topics.length;
    final mascotHint = _mascotMessage(
      dueCount: dueIds.length,
      masteredInPack: masteredInPack,
      totalCount: topics.length,
    );
    final noMotion = widget.reduceMotion ||
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    return CustomScrollView(
      controller: _scrollController,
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
                      Text('学习', style: textTheme.displayLarge),
                      const SizedBox(height: 4),
                      Text(
                        '$packTitle · 已掌握 $masteredInPack/${topics.length}',
                        style: textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Builder(
                  builder: (_) {
                    final nextTopic = topics.isEmpty
                        ? null
                        : topics.firstWhere(
                            (t) => t.id == _focusedTopicId,
                            orElse: () => topics.firstWhere(
                              (t) => !widget.masteredIds.contains(t.id),
                              orElse: () => topics.first,
                            ),
                          );
                    final nextLesson = nextTopic != null
                        ? widget.lessonsByTopicId[nextTopic.id]
                        : null;
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;
                    final heroBg = isDark
                        ? const Color(0xFF1E1C19)
                        : const Color(0xFF171614);
                    const heroFg = Color(0xFFF2EDE3);
                    const heroMuted = Color(0xFFB5AEA2);
                    return Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: heroBg,
                        borderRadius: BorderRadius.circular(
                          InkWeaveTokens.radiusLarge,
                        ),
                        border: isDark
                            ? Border.all(
                                color: const Color(0xFF332F2A),
                                width: 0.75,
                              )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                dueIds.isNotEmpty
                                    ? '继续学习 · 待复习 ${dueIds.length}'
                                    : '继续学习',
                                style: textTheme.labelSmall?.copyWith(
                                  color: heroMuted,
                                ),
                              ),
                              Text(
                                '$masteredInPack/${topics.length}',
                                style: textTheme.labelMedium?.copyWith(
                                  color: heroFg,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            nextTopic?.titleZh ?? packTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              color: heroFg,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: progress.clamp(0.0, 1.0),
                              minHeight: 3,
                              color: heroFg,
                              backgroundColor:
                                  heroFg.withValues(alpha: 0.2),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              FilledButton(
                                onPressed: nextTopic == null
                                    ? null
                                    : () {
                                        if (nextLesson != null &&
                                            widget.onOpenLesson != null) {
                                          widget.onOpenLesson!(nextLesson);
                                        } else {
                                          setState(() {
                                            _focusedTopicId = nextTopic.id;
                                            _flippedIds.add(nextTopic.id);
                                            _filter = 'all';
                                            _query = '';
                                            _searchController.clear();
                                          });
                                          _scheduleRevealTopic(nextTopic.id);
                                          widget.onShowToast(
                                            '已展开「${nextTopic.titleZh}」自测卡',
                                          );
                                        }
                                      },
                                style: FilledButton.styleFrom(
                                  backgroundColor: heroFg,
                                  foregroundColor: const Color(0xFF171614),
                                  minimumSize: const Size(0, 42),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      InkWeaveTokens.radiusSmall,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  nextLesson != null ? '进入微课' : '开始自测',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: widget.onOpenCatalog,
                                style: TextButton.styleFrom(
                                  foregroundColor: heroMuted,
                                ),
                                child: const Text('换包'),
                              ),
                              TextButton(
                                onPressed: widget.onOpenHotspots,
                                style: TextButton.styleFrom(
                                  foregroundColor: heroFg,
                                ),
                                child: const Text('看热点'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                // 「墨迹 Inky」陪伴卡片：使用真实单色 SVG 资产 + 状态驱动提示，告别颜文字
                GroupedCard(
                  onTap: () => setState(() => _tipIndex += 1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.7),
                            width: 0.75,
                          ),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            BundledAssets.brandIcon192(
                              Theme.of(context).brightness,
                            ),
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: scheme.primary,
                              alignment: Alignment.center,
                              child: Icon(
                                Icons.code_rounded,
                                size: 20,
                                color: scheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              InkWeaveTokens.mascotName,
                              style: textTheme.labelMedium,
                            ),
                            const SizedBox(height: 2),
                            Text(mascotHint, style: textTheme.bodySmall),
                          ],
                        ),
                      ),

                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: GroupedCard(
                        onTap: () => _openKnowledgeCloudPage(topics),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.account_tree_outlined,
                              size: 18,
                              color: scheme.onSurface,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '知识云图',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.edges.isNotEmpty
                                        ? '${widget.edges.length} 条依赖'
                                        : '依赖路径',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GroupedCard(
                        onTap: () => _openLearningRhythmPage(topics),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                              color: dueIds.isNotEmpty
                                  ? scheme.tertiary
                                  : scheme.onSurface,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '学习节律',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    dueIds.isNotEmpty
                                        ? '待复习 ${dueIds.length}'
                                        : '90 天热力图',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: dueIds.isNotEmpty
                                          ? scheme.tertiary
                                          : scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: scheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Padding(
                  key: _topicHeaderKey,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '核心节点（${filtered.length}）',
                    style: textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    hintText: '搜索当前包节点标题或摘要',
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final entry in [
                        ('all', '全部'),
                        ('due', '待复习 (${dueIds.length})'),
                        ('beginner', '入门'),
                        ('intermediate', '进阶'),
                        if (hasAdvanced) ('advanced', '高阶'),
                        ('unmastered', '未掌握'),
                        ('bookmarked', '仅收藏'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            selected: _filter == entry.$1,
                            label: Text(entry.$2),
                            onSelected: (_) =>
                                setState(() => _filter = entry.$1),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (filtered.isEmpty)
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
                child: Text('当前筛选条件下没有匹配节点。', style: textTheme.bodyMedium),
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
            sliver: SliverList.separated(
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final topic = filtered[index];
                return KeyedSubtree(
                  key: _topicKeys.putIfAbsent(topic.id, GlobalKey.new),
                  child: _TopicCard(
                  key: ValueKey('topic-card-${topic.id}'),
                  topic: topic,
                  flipped: _flippedIds.contains(topic.id),
                  mastered: widget.masteredIds.contains(topic.id),
                  bookmarked: widget.bookmarkedIds.contains(topic.id),
                  reduceMotion: noMotion,
                  onFlip: () {
                    setState(() {
                      if (!_flippedIds.remove(topic.id)) {
                        _flippedIds.add(topic.id);
                      }
                    });
                  },
                  onToggleMastered: () {
                    widget.onToggleMastered(topic.id);
                    widget.onShowToast('已更新「${topic.titleZh}」掌握状态');
                  },
                  note: widget.topicNotes[topic.id],
                  reviewState: widget.reviewStates[topic.id],
                  onRateReview: widget.onRateReview == null
                      ? null
                      : (grade) => widget.onRateReview!(topic.id, grade),
                  onEditNote:
                      widget.onSaveNote == null ? null : () => _editNote(topic),
                  onToggleBookmark: () => widget.onToggleBookmark(topic.id),
                  onOpenLesson: (widget.onOpenLesson != null &&
                          widget.lessonsByTopicId.containsKey(topic.id))
                      ? () => widget
                          .onOpenLesson!(widget.lessonsByTopicId[topic.id]!)
                      : null,
                ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    super.key,
    required this.topic,
    required this.flipped,
    required this.mastered,
    required this.bookmarked,
    required this.reduceMotion,
    required this.onFlip,
    required this.onToggleMastered,
    required this.onToggleBookmark,
    this.note,
    this.onEditNote,
    this.reviewState,
    this.onRateReview,
    this.onOpenLesson,
  });

  final TopicItem topic;
  final bool flipped;
  final bool mastered;
  final bool bookmarked;
  final bool reduceMotion;
  final VoidCallback onFlip;
  final VoidCallback onToggleMastered;
  final VoidCallback onToggleBookmark;
  final String? note;
  final VoidCallback? onEditNote;
  final ReviewState? reviewState;
  final ValueChanged<ReviewGrade>? onRateReview;
  final VoidCallback? onOpenLesson;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GroupedCard(
      onTap: onFlip,
      padding: const EdgeInsets.all(16),
      borderColor: flipped ? scheme.primary : null,
      borderWidth: flipped ? 1.5 : InkWeaveTokens.separatorWidth,
      child: AnimatedSize(
        duration: reduceMotion
            ? InkWeaveTokens.reducedDuration
            : InkWeaveTokens.snappyDuration,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    flipped ? '自测回忆 · ${topic.titleZh}' : topic.titleZh,
                    style: textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  tooltip: bookmarked ? '取消收藏' : '收藏节点',
                  onPressed: onToggleBookmark,
                  constraints: const BoxConstraints(
                    minWidth: InkWeaveTokens.minTouch,
                    minHeight: InkWeaveTokens.minTouch,
                  ),
                  icon: Icon(
                    bookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 19,
                    color: bookmarked ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: flipped
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    borderRadius:
                        BorderRadius.circular(InkWeaveTokens.radiusTag),
                  ),
                  child: Text(
                    flipped ? '收起详解' : topic.difficultyLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: flipped ? scheme.onPrimary : scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            AnimatedSwitcher(
              duration: reduceMotion
                  ? InkWeaveTokens.reducedDuration
                  : InkWeaveTokens.microDuration,
              child: !flipped
                  ? Align(
                      key: const ValueKey('front'),
                      alignment: Alignment.centerLeft,
                      child: InkInlineText(topic.summaryZh, style: textTheme.bodySmall),
                    )
                  : Column(
                      key: const ValueKey('back'),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '自测清单（${topic.difficultyLabel}）：',
                          style: textTheme.labelMedium
                              ?.copyWith(color: scheme.onSurface),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '1. 用一句话说出「${topic.titleZh}」解决的核心问题\n2. 回忆一个常见边界条件或容易踩的坑',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (note != null && note!.isNotEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(
                                InkWeaveTokens.radiusSmall,
                              ),
                            ),
                            child: Text('笔记：$note', style: textTheme.bodySmall),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton(
                              onPressed: onToggleMastered,
                              style: FilledButton.styleFrom(
                                minimumSize:
                                    const Size(0, InkWeaveTokens.minTouch),
                                shape: const StadiumBorder(),
                              ),
                              child: Text(mastered ? '已掌握' : '标为已掌握'),
                            ),
                            if (onEditNote != null)
                              TextButton(
                                onPressed: onEditNote,
                                style: TextButton.styleFrom(
                                  minimumSize:
                                      const Size(0, InkWeaveTokens.minTouch),
                                ),
                                child: Text(
                                  (note != null && note!.isNotEmpty)
                                      ? '编辑笔记'
                                      : '写笔记',
                                ),
                              ),
                            if (onOpenLesson != null)
                              OutlinedButton(
                                onPressed: onOpenLesson,
                                style: OutlinedButton.styleFrom(
                                  minimumSize:
                                      const Size(0, InkWeaveTokens.minTouch),
                                  shape: const StadiumBorder(),
                                ),
                                child: const Text('开始微课'),
                              ),
                          ],
                        ),
                        if (onRateReview != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            '复习评分（仅更新下次复习间隔，不覆盖上方掌握状态）',
                            style: textTheme.labelSmall,
                          ),
                          const SizedBox(height: 6),
                          Builder(
                            builder: (_) {
                              final previews = ReviewScheduler.previewIntervals(
                                topicId: topic.id,
                                previous: reviewState,
                              );
                              return Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  for (final g in const [
                                    (ReviewGrade.again, '重学'),
                                    (ReviewGrade.hard, '困难'),
                                    (ReviewGrade.good, '良好'),
                                    (ReviewGrade.easy, '简单'),
                                  ])
                                    OutlinedButton(
                                      onPressed: () => onRateReview!(g.$1),
                                      style: OutlinedButton.styleFrom(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            InkWeaveTokens.radiusTag,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        minimumSize: const Size(
                                          InkWeaveTokens.minTouch,
                                          InkWeaveTokens.minTouch,
                                        ),
                                      ),
                                      child: Text(
                                        '${g.$2} · ${previews[g.$1] ?? ''}',
                                        style: textTheme.labelMedium,
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                          if (reviewState != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              reviewState!.isDue(DateTime.now().toUtc())
                                  ? '复习状态：已到期（稳定性 ${reviewState!.stabilityDays.toStringAsFixed(1)} 天）'
                                  : '下次稳定性：${reviewState!.stabilityDays.toStringAsFixed(1)} 天 · 已复习 ${reviewState!.reps} 次',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
