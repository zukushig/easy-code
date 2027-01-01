import 'package:material_ui/material_ui.dart';
import '../data/review_scheduler.dart';
import '../data/seed_data.dart';
import '../models/codetree_models.dart';
import '../models/lesson_v2_models.dart';
import '../theme/ink_weave_tokens.dart';
import '../widgets/grouped_card.dart';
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
    this.activePackTitle,
    this.topicNotes = const {},
    this.onSaveNote,
    this.edges = const [],
    this.reviewStates = const {},
    this.onRateReview,
    this.lessonsByTopicId = const {},
    this.onOpenLesson,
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
  final String? activePackTitle;
  final Map<String, String> topicNotes;
  final void Function(String topicId, String note)? onSaveNote;
  final List<PackEdge> edges;
  final Map<String, ReviewState> reviewStates;
  final void Function(String topicId, ReviewGrade grade)? onRateReview;
  final Map<String, LessonV2> lessonsByTopicId;
  final ValueChanged<LessonV2>? onOpenLesson;

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  final Set<String> _flippedIds = {};
  String _query = '';
  String _filter = 'all';
  String? _focusedTopicId;
  int _moodIndex = 0;

  static const _moods = [
    ('(•‿•)', '点我换条学习锦囊，或下拉探索核心知识节点。'),
    ('(^‿^)', '墨迹记下啦！切换节点时顺手对比前置关系，能少走一半弯路。'),
    ('(¬‿¬)', '先猜输出再运行，比直接复制粘贴记得牢 3 倍。'),
    ('(•̀ᴗ•́)✧', '状态在线！保持节奏，点亮下一颗节点。'),
  ];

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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final topics = widget.topics ?? SeedData.topics;
    final packTitle = widget.activePackTitle ?? SeedData.activePackTitle;
    final q = _query.trim().toLowerCase();
    final now = DateTime.now().toUtc();
    final packTopicIds = topics.map((t) => t.id).toSet();
    // 待复习仅统计当前知识包内节点，避免切换知识包后把其它包的复习项计入当前筛选。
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
    final mood = _moods[_moodIndex];

    return ListView(
      physics: inkBounceScrollPhysics,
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
              Text('学习', style: textTheme.displayLarge),
              const SizedBox(height: 4),
              Text(
                '当前路径 · $packTitle',
                style: textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GroupedCard(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('学习进度', style: textTheme.labelMedium),
                        Text(
                          '$masteredInPack / ${topics.length}',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(packTitle, style: textTheme.titleMedium),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(InkWeaveTokens.radiusPill),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 6,
                        color: scheme.primary,
                        backgroundColor: scheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '每日目标 ${widget.dailyGoal} 节点 · 上游源 zukushig/easy-code',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const GroupedSeparator(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '离线知识包 & 科技热点',
                            style: textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '已索引 ${InkWeaveTokens.packCount} 套，支持 GitHub 增量同步',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: widget.onOpenCatalog,
                      child: const Text('换包'),
                    ),
                    const SizedBox(width: 4),
                    FilledButton(
                      onPressed: widget.onOpenHotspots,
                      style: FilledButton.styleFrom(
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('看热点'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // 「墨迹 Inky」陪伴卡片
        GroupedCard(
          onTap: () =>
              setState(() => _moodIndex = (_moodIndex + 1) % _moods.length),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: InkWeaveTokens.minTouch,
                height: InkWeaveTokens.minTouch,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  mood.$1,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('墨猫 · ${InkWeaveTokens.mascotName}',
                        style: textTheme.labelMedium),
                    const SizedBox(height: 2),
                    Text(mood.$2, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        KnowledgeCloudView(
          topics: topics,
          edges: widget.edges,
          focusedId: _focusedTopicId,
          onSelectTopic: (id) {
            setState(() => _focusedTopicId = id);
            final hit = topics.where((t) => t.id == id);
            if (hit.isNotEmpty) {
              widget.onShowToast('已聚焦「${hit.first.titleZh}」');
            }
          },
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text('核心节点（${filtered.length}）', style: textTheme.titleMedium),
        ),
        const SizedBox(height: 10),
        TextField(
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
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() => _filter = entry.$1),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          GroupedCard(
            padding: const EdgeInsets.all(16),
            child: Text('当前筛选条件下没有匹配节点。', style: textTheme.bodyMedium),
          ),
        for (final topic in filtered) ...[
          _TopicCard(
            topic: topic,
            flipped: _flippedIds.contains(topic.id),
            mastered: widget.masteredIds.contains(topic.id),
            bookmarked: widget.bookmarkedIds.contains(topic.id),
            onFlip: () {
              setState(() {
                if (!_flippedIds.remove(topic.id)) _flippedIds.add(topic.id);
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
                ? () => widget.onOpenLesson!(widget.lessonsByTopicId[topic.id]!)
                : null,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.flipped,
    required this.mastered,
    required this.bookmarked,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  flipped ? '翻面 · 自测回忆' : topic.titleZh,
                  style: textTheme.titleSmall,
                ),
              ),
              TextButton(
                onPressed: onToggleBookmark,
                child: Text(bookmarked ? '已收藏' : '收藏'),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color:
                      flipped ? scheme.primary : scheme.surfaceContainerHighest,
                  borderRadius:
                      BorderRadius.circular(InkWeaveTokens.radiusPill),
                ),
                child: Text(
                  flipped ? '点我翻回' : topic.difficultyLabel,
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
          if (!flipped)
            Text(topic.summaryZh, style: textTheme.bodySmall)
          else ...[
            Text(
              '自测提示：试着用一句话向朋友解释「${topic.titleZh}」。',
              style: textTheme.bodySmall?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 10),
            if (note != null && note!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius:
                      BorderRadius.circular(InkWeaveTokens.radiusSmall),
                ),
                child: Text('笔记：$note', style: textTheme.bodySmall),
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                FilledButton(
                  onPressed: onToggleMastered,
                  style: FilledButton.styleFrom(shape: const StadiumBorder()),
                  child: Text(mastered ? '已掌握 ✓' : '标为已掌握'),
                ),
                if (onEditNote != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: onEditNote,
                    child: Text(
                      (note != null && note!.isNotEmpty) ? '编辑笔记' : '写笔记',
                    ),
                  ),
                ],
                if (onOpenLesson != null) ...[
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: onOpenLesson,
                    style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                    child: const Text('开始微课'),
                  ),
                ],
              ],
            ),
            if (onRateReview != null) ...[
              const SizedBox(height: 10),
              Wrap(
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
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        minimumSize: const Size(0, 32),
                      ),
                      child: Text(g.$2, style: textTheme.labelSmall),
                    ),
                ],
              ),
              if (reviewState != null) ...[
                const SizedBox(height: 6),
                Text(
                  reviewState!.isDue(DateTime.now().toUtc())
                      ? '复习状态：已到期（稳定性 ${reviewState!.stabilityDays.toStringAsFixed(1)} 天）'
                      : '下次复习稳定性：${reviewState!.stabilityDays.toStringAsFixed(1)} 天 · 已复习 ${reviewState!.reps} 次',
                  style: textTheme.bodySmall,
                ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
